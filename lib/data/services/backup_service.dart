import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:archive/archive_io.dart';
import 'package:file_picker/file_picker.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as p;

import '../../core/constants/hive_constants.dart';
import '../../core/utils/image_utils.dart';
import '../models/space.dart';
import '../models/location.dart';
import '../models/item.dart';
import '../models/item_image.dart';
import '../models/tag.dart';
import '../models/suite.dart';
import '../models/reminder.dart';
import '../models/app_settings.dart';
import '../models/category.dart';
import '../models/daily_suite_plan.dart';

class BackupMeta {
  final String version;
  final String exportedAt;
  final int spaceCount, locationCount, itemCount, imageCount;
  final int tagCount, suiteCount, reminderCount, fileSize;
  const BackupMeta({
    required this.version,
    required this.exportedAt,
    required this.spaceCount,
    required this.locationCount,
    required this.itemCount,
    required this.imageCount,
    required this.tagCount,
    required this.suiteCount,
    required this.reminderCount,
    required this.fileSize,
  });
}

class BackupResult {
  final bool success;
  final String? message;
  final String? filePath;
  const BackupResult({required this.success, this.message, this.filePath});
}

class BackupService {
  static const _maxArchiveBytes = 100 * 1024 * 1024;
  static const _maxArchiveEntries = 5000;
  static const _maxUncompressedBytes = 250 * 1024 * 1024;
  static const _maxDataJsonBytes = 5 * 1024 * 1024;
  static const _maxImageBytes = 20 * 1024 * 1024;

  final Future<void> Function(String stage)? _beforeImportStage;

  String? _lastPreviewError;

  String? get lastPreviewError => _lastPreviewError;

  BackupService({Future<void> Function(String stage)? beforeImportStage})
    : _beforeImportStage = beforeImportStage;

  Future<BackupResult> export({
    void Function(String step, double progress)? onProgress,
    String? filePath,
  }) async {
    try {
      onProgress?.call('Collecting data...', 0.0);

      final imageSources = <String, String>{};
      String? imageReference(String? sourcePath, String targetName) {
        if (sourcePath == null) return null;
        final archiveName = '$targetName${p.extension(sourcePath)}';
        imageSources[archiveName] = sourcePath;
        return archiveName;
      }

      final data = {
        'version': '1.0.0',
        'exportedAt': DateTime.now().toIso8601String(),
        'spaces': Hive.box<Space>(kSpacesBox).values.map((space) {
          final json = space.toJson();
          json['photoPath'] = imageReference(
            space.photoPath,
            'space_${space.id}',
          );
          return json;
        }).toList(),
        'locations': Hive.box<Location>(kLocationsBox).values.map((location) {
          final json = location.toJson();
          json['photoPath'] = imageReference(
            location.photoPath,
            'location_${location.id}',
          );
          return json;
        }).toList(),
        'items': Hive.box<Item>(
          kItemsBox,
        ).values.map((e) => e.toJson()).toList(),
        'itemImages': Hive.box<ItemImage>(kItemImagesBox).values.map((image) {
          final json = image.toJson();
          json['filePath'] = imageReference(
            image.filePath,
            'item_image_${image.id}',
          );
          return json;
        }).toList(),
        'tags': Hive.box<Tag>(kTagsBox).values.map((e) => e.toJson()).toList(),
        'suites': Hive.box<Suite>(
          kSuitesBox,
        ).values.map((e) => e.toJson()).toList(),
        'reminders': Hive.box<Reminder>(
          kRemindersBox,
        ).values.map((e) => e.toJson()).toList(),
        'categories': Hive.box<Category>(
          kCategoriesBox,
        ).values.map((e) => e.toJson()).toList(),
        'dailyBagPlans': Hive.box<DailySuitePlan>(
          kDailySuitePlansBox,
        ).values.map((e) => e.toJson()).toList(),
        'settings': Hive.box<AppSettings>(
          kSettingsBox,
        ).values.map((e) => e.toJson()).toList(),
      };
      final settingsJson = data['settings'] as List<Map<String, dynamic>>;
      if (settingsJson.length > 1) {
        throw StateError('Settings storage contains multiple records');
      }
      for (final setting in settingsJson) {
        final avatars =
            (setting['identityAvatars'] as List?)?.cast<String?>().toList() ??
            <String?>[];
        setting['identityAvatars'] = [
          for (var index = 0; index < avatars.length; index++)
            imageReference(avatars[index], 'identity_avatar_$index'),
        ];
      }

      onProgress?.call('Serializing...', 0.15);
      final jsonBytes = utf8.encode(
        const JsonEncoder.withIndent('  ').convert(data),
      );
      if (jsonBytes.length > _maxDataJsonBytes) {
        throw const FormatException('Backup data is too large');
      }

      onProgress?.call('Collecting images...', 0.25);
      final archiveEntries = <({String name, Uint8List bytes})>[
        (name: 'data.json', bytes: Uint8List.fromList(jsonBytes)),
      ];

      final imageEntries = imageSources.entries.toList();
      if (imageEntries.length + 1 > _maxArchiveEntries) {
        throw const FormatException('Backup contains too many files');
      }
      var expectedUncompressedBytes = jsonBytes.length;
      for (final entry in imageEntries) {
        final file = File(entry.value);
        if (!await file.exists()) {
          throw const FileSystemException('Referenced image does not exist');
        }
        final length = await file.length();
        if (length > _maxImageBytes) {
          throw const FormatException('Backup image is too large');
        }
        expectedUncompressedBytes += length;
        if (expectedUncompressedBytes > _maxUncompressedBytes) {
          throw const FormatException('Backup expands to too much data');
        }
      }

      var actualUncompressedBytes = jsonBytes.length;
      for (var i = 0; i < imageEntries.length; i++) {
        final entry = imageEntries[i];
        final fileBytes = await File(entry.value).readAsBytes();
        if (fileBytes.length > _maxImageBytes) {
          throw const FormatException('Backup image is too large');
        }
        actualUncompressedBytes += fileBytes.length;
        if (actualUncompressedBytes > _maxUncompressedBytes) {
          throw const FormatException('Backup expands to too much data');
        }
        archiveEntries.add((name: 'images/${entry.key}', bytes: fileBytes));
        onProgress?.call(
          'Packing image ${i + 1}/${imageEntries.length}...',
          0.25 +
              (0.4 *
                  (i + 1) /
                  (imageEntries.isEmpty ? 1 : imageEntries.length)),
        );
      }

      onProgress?.call('Compressing...', 0.65);
      final zipBytes = await Isolate.run(
        () => _encodeBackupArchive(archiveEntries),
      );
      if (zipBytes == null) {
        return const BackupResult(
          success: false,
          message: 'Compression failed',
        );
      }
      if (zipBytes.length > _maxArchiveBytes) {
        throw const FormatException('Backup file is too large');
      }

      onProgress?.call('Saving file...', 0.9);
      final result =
          filePath ??
          await FilePicker.platform.saveFile(
            dialogTitle: 'Save Backup',
            fileName:
                'orangze_backup_${DateTime.now().millisecondsSinceEpoch}.orangze',
            bytes: zipBytes,
          );
      if (result == null) {
        return const BackupResult(success: false, message: 'Cancelled');
      }
      if (filePath != null) {
        await File(filePath).writeAsBytes(zipBytes);
      }

      onProgress?.call('Done', 1.0);
      return BackupResult(success: true, filePath: result);
    } catch (error) {
      return BackupResult(success: false, message: _safeErrorMessage(error));
    }
  }

  Future<BackupMeta?> preview(String filePath) async {
    _lastPreviewError = null;
    try {
      final extension = p.extension(filePath).toLowerCase();
      if (extension != '.orangze' && extension != '.zip') {
        throw const FormatException('Use .orangze files');
      }
      final file = File(filePath);
      if (!await file.exists()) return null;
      if (await file.length() > _maxArchiveBytes) return null;
      final bytes = await file.readAsBytes();
      final decoded = await _decodeArchiveOffThread(bytes);
      if (decoded.dataJsonBytes == null) return null;
      final jsonStr = utf8.decode(decoded.dataJsonBytes!);
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      _validateBackupStructure(data, decoded.dataJsonCount);
      _validatePreviewData(data, decoded.imageEntries);
      return BackupMeta(
        version: data['version'] ?? '?',
        exportedAt: data['exportedAt'] ?? '?',
        spaceCount: (data['spaces'] as List?)?.length ?? 0,
        locationCount: (data['locations'] as List?)?.length ?? 0,
        itemCount: (data['items'] as List?)?.length ?? 0,
        imageCount: decoded.imageEntries.length,
        tagCount: (data['tags'] as List?)?.length ?? 0,
        suiteCount: (data['suites'] as List?)?.length ?? 0,
        reminderCount: (data['reminders'] as List?)?.length ?? 0,
        fileSize: bytes.length,
      );
    } catch (error) {
      _lastPreviewError = _safeErrorMessage(error);
      return null;
    }
  }

  Future<BackupResult> import({
    void Function(String step, double progress)? onProgress,
    String? filePath,
  }) async {
    try {
      if (filePath == null) {
        final pick = await FilePicker.platform.pickFiles(type: FileType.any);
        if (pick == null || pick.files.isEmpty) {
          return const BackupResult(success: false, message: 'Cancelled');
        }
        filePath = pick.files.first.path;
        if (filePath == null) {
          return const BackupResult(
            success: false,
            message: 'No file selected',
          );
        }
      }

      final ext = p.extension(filePath).toLowerCase();
      if (ext != '.orangze' && ext != '.zip') {
        return const BackupResult(
          success: false,
          message: 'Use .orangze files',
        );
      }

      onProgress?.call('Reading file...', 0.05);
      final file = File(filePath);
      if (await file.length() > _maxArchiveBytes) {
        return const BackupResult(
          success: false,
          message: 'Backup file is too large',
        );
      }
      final bytes = await file.readAsBytes();
      final decoded = await _decodeArchiveOffThread(bytes);

      onProgress?.call('Extracting...', 0.1);
      final dataJsonBytes = decoded.dataJsonBytes;
      if (dataJsonBytes == null) {
        return const BackupResult(
          success: false,
          message: 'data.json not found',
        );
      }

      final jsonStr = utf8.decode(dataJsonBytes);
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      _validateBackupStructure(data, decoded.dataJsonCount);
      if (data['version'] != '1.0.0') {
        return const BackupResult(
          success: false,
          message: 'Unsupported backup version',
        );
      }

      final spaces = _decode(data, kSpacesBox, Space.fromJson);
      final locations = _decode(data, kLocationsBox, Location.fromJson);
      for (final location in locations) {
        location.parentId = null;
      }
      final items = _decode(data, kItemsBox, Item.fromJson);
      final images = _decode(data, kItemImagesBox, ItemImage.fromJson);
      final tags = _decode(data, kTagsBox, Tag.fromJson);
      final suites = _decode(data, kSuitesBox, Suite.fromJson);
      final reminders = _decode(data, kRemindersBox, Reminder.fromJson);
      final categories = _decode(data, kCategoriesBox, Category.fromJson);
      final dailyBags = _canonicalizeDailyBags(
        _decodeDailyBags(data, suites, items),
      );
      final settings = _decode(data, kSettingsBox, AppSettings.fromJson);
      if (settings.length > 1) {
        throw const FormatException(
          'Backup contains multiple settings records',
        );
      }
      _normalizeSettings(settings, items);
      _normalizeSuites(suites, settings);
      _validateReferences(
        spaces,
        locations,
        items,
        images,
        tags,
        suites,
        reminders,
        categories,
        dailyBags,
        settings,
      );

      final imgEntries = decoded.imageEntries;
      onProgress?.call('Preparing ${imgEntries.length} images...', 0.15);
      final archiveImages = <String, List<int>>{};
      for (final e in imgEntries) {
        final fileName = p.basename(e.name);
        if (archiveImages.containsKey(fileName)) {
          throw const FormatException('Backup contains duplicate image names');
        }
        archiveImages[fileName] = e.bytes;
      }
      _validateReferencedImages(
        spaces,
        locations,
        images,
        settings,
        archiveImages,
      );
      final imageWrites = <({String path, List<int> bytes})>[];
      final imgDir = await getImageDirectoryPath();
      for (final image in images) {
        image.filePath = _restoreImagePath(
          image.filePath,
          'item_image_${image.id}',
          archiveImages,
          imageWrites,
          imgDir,
        );
      }
      for (final space in spaces) {
        if (space.photoPath == null) continue;
        space.photoPath = _restoreImagePath(
          space.photoPath!,
          'space_${space.id}',
          archiveImages,
          imageWrites,
          imgDir,
        );
      }
      for (final location in locations) {
        if (location.photoPath == null) continue;
        location.photoPath = _restoreImagePath(
          location.photoPath!,
          'location_${location.id}',
          archiveImages,
          imageWrites,
          imgDir,
        );
      }
      for (final setting in settings) {
        for (var index = 0; index < setting.identityAvatars.length; index++) {
          final avatar = setting.identityAvatars[index];
          if (avatar == null) continue;
          setting.identityAvatars[index] = _restoreImagePath(
            avatar,
            'identity_avatar_$index',
            archiveImages,
            imageWrites,
            imgDir,
          );
        }
      }

      onProgress?.call('Restoring data...', 0.55);

      final previousValues = <String, List<Map<String, dynamic>>>{
        kSpacesBox: Hive.box<Space>(
          kSpacesBox,
        ).values.map((value) => value.toJson()).toList(),
        kLocationsBox: Hive.box<Location>(
          kLocationsBox,
        ).values.map((value) => value.toJson()).toList(),
        kItemsBox: Hive.box<Item>(
          kItemsBox,
        ).values.map((value) => value.toJson()).toList(),
        kItemImagesBox: Hive.box<ItemImage>(
          kItemImagesBox,
        ).values.map((value) => value.toJson()).toList(),
        kTagsBox: Hive.box<Tag>(
          kTagsBox,
        ).values.map((value) => value.toJson()).toList(),
        kSuitesBox: Hive.box<Suite>(
          kSuitesBox,
        ).values.map((value) => value.toJson()).toList(),
        kRemindersBox: Hive.box<Reminder>(
          kRemindersBox,
        ).values.map((value) => value.toJson()).toList(),
        kCategoriesBox: Hive.box<Category>(
          kCategoriesBox,
        ).values.map((value) => value.toJson()).toList(),
        kSettingsBox: Hive.box<AppSettings>(
          kSettingsBox,
        ).values.map((value) => value.toJson()).toList(),
        kDailySuitePlansBox: Hive.box<DailySuitePlan>(
          kDailySuitePlansBox,
        ).values.map((value) => value.toJson()).toList(),
      };
      final previousImages = <String, List<int>?>{};

      Future<void> restore<T>(
        String boxName,
        List<T> values, {
        bool useSingleton = false,
      }) async {
        final box = Hive.box<T>(boxName);
        await box.clear();
        for (final obj in values) {
          if (useSingleton) {
            await box.put('singleton', obj);
          } else {
            await box.put((obj as dynamic).id, obj);
          }
        }
      }

      try {
        await _beforeImportStage?.call(kSpacesBox);
        await restore<Space>(kSpacesBox, spaces);
        await _beforeImportStage?.call(kLocationsBox);
        await restore<Location>(kLocationsBox, locations);
        await _beforeImportStage?.call(kItemsBox);
        await restore<Item>(kItemsBox, items);
        await _beforeImportStage?.call(kItemImagesBox);
        await restore<ItemImage>(kItemImagesBox, images);
        await _beforeImportStage?.call(kTagsBox);
        await restore<Tag>(kTagsBox, tags);
        await _beforeImportStage?.call(kSuitesBox);
        await restore<Suite>(kSuitesBox, suites);
        await _beforeImportStage?.call(kRemindersBox);
        await restore<Reminder>(kRemindersBox, reminders);
        await _beforeImportStage?.call(kCategoriesBox);
        await restore<Category>(kCategoriesBox, categories);
        await _beforeImportStage?.call(kSettingsBox);
        await restore<AppSettings>(kSettingsBox, settings, useSingleton: true);
        await _beforeImportStage?.call(kDailySuitePlansBox);
        await restore<DailySuitePlan>(kDailySuitePlansBox, dailyBags);
        onProgress?.call('Restoring images...', 0.85);
        for (var i = 0; i < imageWrites.length; i++) {
          final image = imageWrites[i];
          final existingFile = File(image.path);
          previousImages[image.path] = await existingFile.exists()
              ? await existingFile.readAsBytes()
              : null;
          await File(image.path).writeAsBytes(image.bytes);
          await _beforeImportStage?.call('image:$i');
        }
      } catch (_) {
        await _restorePreviousValues(previousValues);
        for (final image in imageWrites) {
          if (!previousImages.containsKey(image.path)) continue;
          final previousBytes = previousImages[image.path];
          if (previousBytes == null) {
            await deleteImageFile(image.path);
          } else {
            await File(image.path).writeAsBytes(previousBytes);
          }
        }
        rethrow;
      }

      try {
        await _removeUnreferencedImages(spaces, locations, images, settings);
      } catch (_) {
        // The imported data is committed. Orphan cleanup can be retried later.
      }

      onProgress?.call('Done', 1.0);
      return const BackupResult(success: true);
    } catch (error) {
      return BackupResult(success: false, message: _safeErrorMessage(error));
    }
  }

  String _safeErrorMessage(Object error) {
    if (error is FormatException) return error.message;
    if (error is ArgumentError) {
      return error.message?.toString() ?? 'Invalid backup data';
    }
    if (error is FileSystemException) return 'Unable to read backup file';
    return 'Backup operation failed';
  }

  List<T> _decode<T>(
    Map<String, dynamic> data,
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final raw = data[key];
    if (raw == null) throw FormatException('Backup is missing $key');
    if (raw is! List) throw FormatException('$key must be a list');
    return raw.map((value) {
      if (value is! Map<String, dynamic>) {
        throw FormatException('$key contains invalid data');
      }
      return fromJson(value);
    }).toList();
  }

  Future<_DecodedBackupArchive> _decodeArchiveOffThread(Uint8List bytes) =>
      Isolate.run(
        () => _decodeAndValidateBackupArchive(
          bytes,
          maxEntries: _maxArchiveEntries,
          maxDataJsonBytes: _maxDataJsonBytes,
          maxImageBytes: _maxImageBytes,
          maxUncompressedBytes: _maxUncompressedBytes,
        ),
      );

  void _validateBackupStructure(Map<String, dynamic> data, int dataJsonCount) {
    const requiredLists = [
      kSpacesBox,
      kLocationsBox,
      kItemsBox,
      kItemImagesBox,
      kTagsBox,
      kSuitesBox,
      kRemindersBox,
      kCategoriesBox,
      kSettingsBox,
    ];
    if (data['version'] is! String || data['exportedAt'] is! String) {
      throw const FormatException('Backup is missing version metadata');
    }
    for (final key in requiredLists) {
      if (!data.containsKey(key) || data[key] is! List) {
        throw FormatException('Backup is missing $key');
      }
    }
    if (!data.containsKey('dailyBagPlans') &&
        !data.containsKey(kDailySuitePlansBox)) {
      throw const FormatException('Backup is missing daily plans');
    }
    if (dataJsonCount != 1) {
      throw const FormatException('Backup must contain exactly one data.json');
    }
  }

  void _validateReferences(
    List<Space> spaces,
    List<Location> locations,
    List<Item> items,
    List<ItemImage> images,
    List<Tag> tags,
    List<Suite> suites,
    List<Reminder> reminders,
    List<Category> categories,
    List<DailySuitePlan> dailySuitePlans,
    List<AppSettings> settings,
  ) {
    final spaceIds = spaces.map((value) => value.id).toSet();
    final locationIds = locations.map((value) => value.id).toSet();
    final itemIds = items.map((value) => value.id).toSet();
    final tagIds = tags.map((value) => value.id).toSet();
    final categoryIds = categories.map((value) => value.id).toSet();
    if ([
      spaces.map((value) => value.id),
      locations.map((value) => value.id),
      items.map((value) => value.id),
      images.map((value) => value.id),
      tags.map((value) => value.id),
      suites.map((value) => value.id),
      reminders.map((value) => value.id),
      categories.map((value) => value.id),
      dailySuitePlans.map((value) => value.id),
    ].any((ids) => ids.length != ids.toSet().length)) {
      throw const FormatException('Backup contains duplicate IDs');
    }
    _validateSafeIds([
      ...spaces.map((value) => value.id),
      ...locations.map((value) => value.id),
      ...items.map((value) => value.id),
      ...images.map((value) => value.id),
      ...tags.map((value) => value.id),
      ...suites.map((value) => value.id),
      ...reminders.map((value) => value.id),
      ...categories.map((value) => value.id),
    ]);
    if (locations.any((value) => !spaceIds.contains(value.spaceId))) {
      throw const FormatException('Backup contains invalid locations');
    }
    if (items.any(
      (value) =>
          !locationIds.contains(value.locationId) ||
          (value.categoryId != null &&
              !categoryIds.contains(value.categoryId)) ||
          value.tags.any((tagId) => !tagIds.contains(tagId)),
    )) {
      throw const FormatException('Backup contains invalid items');
    }
    if (images.any((value) => !itemIds.contains(value.itemId))) {
      throw const FormatException('Backup contains invalid images');
    }
    if (categories.any(
      (value) =>
          value.parentId != null && !categoryIds.contains(value.parentId),
    )) {
      throw const FormatException('Backup contains invalid categories');
    }
    _validateAcyclicParents(
      categories.map((value) => (id: value.id, parentId: value.parentId)),
      'categories',
    );
    final identities = settings.isEmpty
        ? <String>{}
        : settings.single.identities.toSet();
    if (suites.any((value) {
      final members = value.memberItemIds.toSet();
      return value.identity.isEmpty ||
          !identities.contains(value.identity) ||
          members.length != value.memberItemIds.length ||
          members.any((itemId) => !itemIds.contains(itemId)) ||
          members.any(
            (itemId) =>
                items.firstWhere((item) => item.id == itemId).identity !=
                value.identity,
          ) ||
          (value.coverItemId != null && !members.contains(value.coverItemId));
    })) {
      throw const FormatException('Backup contains invalid suites');
    }
    if (reminders.any(
      (value) => value.itemId != null && !itemIds.contains(value.itemId),
    )) {
      throw const FormatException('Backup contains invalid reminders');
    }
    if (settings.isNotEmpty) {
      final setting = settings.single;
      if ((setting.defaultSpaceId != null &&
              !spaceIds.contains(setting.defaultSpaceId)) ||
          (setting.lastUsedLocationId != null &&
              !locationIds.contains(setting.lastUsedLocationId))) {
        throw const FormatException(
          'Backup contains invalid settings references',
        );
      }
    }
    if (dailySuitePlans.any((plan) {
      final planItemIds = plan.itemIds.toSet();
      final checkedSet = plan.checkedItemIds.toSet();
      return plan.schemaVersion != 2 ||
          planItemIds.length != plan.itemIds.length ||
          checkedSet.length != plan.checkedItemIds.length ||
          checkedSet.any((id) => !planItemIds.contains(id)) ||
          !identities.contains(plan.identity) ||
          plan.itemIds.any((id) => !itemIds.contains(id)) ||
          plan.itemIds.any(
            (id) =>
                items.firstWhere((item) => item.id == id).identity !=
                plan.identity,
          );
    })) {
      throw const FormatException('Backup contains invalid daily bags');
    }
  }

  List<DailySuitePlan> _decodeDailyBags(
    Map<String, dynamic> data,
    List<Suite> suites,
    List<Item> items,
  ) {
    if (data.containsKey('dailyBagPlans')) {
      return _decode(data, 'dailyBagPlans', DailySuitePlan.fromJson);
    }
    final legacy = data[kDailySuitePlansBox];
    if (legacy == null) return [];
    if (legacy is! List) {
      throw const FormatException('dailySuitePlans must be a list');
    }
    final validItems = {for (final item in items) item.id: item};
    final suitesById = {for (final suite in suites) suite.id: suite};
    return legacy.map((value) {
      if (value is! Map<String, dynamic>) {
        throw const FormatException('dailySuitePlans contains invalid data');
      }
      final identity = value['identity'] as String;
      final suiteIds = (value['suiteIds'] as List? ?? const []).cast<String>();
      return DailySuitePlan(
        id: value['id'] as String,
        identity: identity,
        date: DateTime.parse(value['date'] as String),
        itemIds: {
          for (final suiteId in suiteIds)
            ...?suitesById[suiteId]?.memberItemIds.where(
              (itemId) => validItems[itemId]?.identity == identity,
            ),
        }.toList(),
      );
    }).toList();
  }

  List<DailySuitePlan> _canonicalizeDailyBags(List<DailySuitePlan> plans) =>
      plans
          .map(
            (plan) => DailySuitePlan(
              id: _dailyBagKey(plan.identity, plan.date),
              identity: plan.identity,
              date: plan.date,
              itemIds: plan.itemIds,
              checkedItemIds: plan.checkedItemIds,
              schemaVersion: plan.schemaVersion,
              createdAt: plan.createdAt,
              updatedAt: plan.updatedAt,
            ),
          )
          .toList();

  String _dailyBagKey(String identity, DateTime date) =>
      '$identity\u0000${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  void _normalizeSettings(List<AppSettings> settings, List<Item> items) {
    for (final setting in settings) {
      final identities = <String>[];
      final avatars = <String?>[];
      final themeColorIndexes = <int>[];
      final itemGridViews = <bool>[];
      final known = <String>{};
      for (var index = 0; index < setting.identities.length; index++) {
        final identity = setting.identities[index];
        final normalized = identity.trim();
        if (normalized.isNotEmpty && known.add(normalized)) {
          identities.add(normalized);
          avatars.add(
            index < setting.identityAvatars.length
                ? setting.identityAvatars[index]
                : null,
          );
          themeColorIndexes.add(
            index < setting.identityThemeColorIndexes.length
                ? setting.identityThemeColorIndexes[index]
                : setting.themeColorIndex,
          );
          itemGridViews.add(
            index < setting.identityItemGridViews.length
                ? setting.identityItemGridViews[index]
                : false,
          );
        }
      }
      for (final item in items) {
        final identity = item.identity?.trim();
        if (identity != null && identity.isNotEmpty && known.add(identity)) {
          identities.add(identity);
          avatars.add(null);
          themeColorIndexes.add(setting.themeColorIndex);
          itemGridViews.add(false);
        }
      }
      if (identities.isEmpty) {
        identities.add('我');
        avatars.add(null);
        themeColorIndexes.add(setting.themeColorIndex);
        itemGridViews.add(false);
      }
      setting.identities = identities;
      setting.identityAvatars = avatars;
      setting.identityThemeColorIndexes = themeColorIndexes;
      setting.identityItemGridViews = itemGridViews;
      if (!identities.contains(setting.activeIdentity)) {
        setting.activeIdentity = identities.first;
      }
    }
  }

  void _normalizeSuites(List<Suite> suites, List<AppSettings> settings) {
    final fallbackIdentity = settings.isEmpty
        ? '我'
        : settings.first.activeIdentity ?? settings.first.identities.first;
    for (final suite in suites) {
      if (suite.identity.isEmpty) suite.identity = fallbackIdentity;
    }
  }

  void _validateAcyclicParents(
    Iterable<({String id, String? parentId})> values,
    String entityName,
  ) {
    final parents = {for (final value in values) value.id: value.parentId};
    for (final id in parents.keys) {
      final visited = <String>{};
      String? currentId = id;
      while (currentId != null) {
        if (!visited.add(currentId)) {
          throw FormatException('Backup contains cyclic $entityName');
        }
        currentId = parents[currentId];
      }
    }
  }

  String _restoreImagePath(
    String sourcePath,
    String targetName,
    Map<String, List<int>> archiveImages,
    List<({String path, List<int> bytes})> imageWrites,
    String imageDirectory,
  ) {
    final sourceName = p.basename(sourcePath);
    final imageBytes = archiveImages[sourceName];
    if (imageBytes == null) {
      throw FormatException('Backup is missing image $sourceName');
    }
    final path = p.join(
      imageDirectory,
      '$targetName${p.extension(sourceName)}',
    );
    imageWrites.add((path: path, bytes: imageBytes));
    return path;
  }

  void _validateSafeIds(Iterable<String> ids) {
    for (final id in ids) {
      if (id.isEmpty ||
          id == '.' ||
          id == '..' ||
          p.isAbsolute(id) ||
          id.contains('/') ||
          id.contains('\\')) {
        throw const FormatException('Backup contains unsafe IDs');
      }
    }
  }

  void _validateReferencedImages(
    List<Space> spaces,
    List<Location> locations,
    List<ItemImage> images,
    List<AppSettings> settings,
    Map<String, List<int>> archiveImages,
  ) {
    final paths = [
      ...spaces.map((value) => value.photoPath),
      ...locations.map((value) => value.photoPath),
      ...images.map((value) => value.filePath),
      ...settings.expand((value) => value.identityAvatars),
    ].whereType<String>();
    for (final path in paths) {
      if (!archiveImages.containsKey(p.basename(path))) {
        throw FormatException('Backup is missing image ${p.basename(path)}');
      }
    }
  }

  Future<void> _removeUnreferencedImages(
    List<Space> spaces,
    List<Location> locations,
    List<ItemImage> images,
    List<AppSettings> settings,
  ) async {
    final referenced = <String?>{
      ...spaces.map((value) => value.photoPath),
      ...locations.map((value) => value.photoPath),
      ...images.map((value) => value.filePath),
      ...settings.expand((value) => value.identityAvatars),
    }.whereType<String>().toSet();
    for (final file in await listAllImageFiles()) {
      if (!referenced.contains(file.path)) await file.delete();
    }
  }

  void _validatePreviewData(
    Map<String, dynamic> data,
    List<({String name, Uint8List bytes})> imageEntries,
  ) {
    if (data['version'] != '1.0.0') {
      throw const FormatException('Unsupported backup version');
    }
    final spaces = _decode(data, kSpacesBox, Space.fromJson);
    final locations = _decode(data, kLocationsBox, Location.fromJson);
    final items = _decode(data, kItemsBox, Item.fromJson);
    final images = _decode(data, kItemImagesBox, ItemImage.fromJson);
    final tags = _decode(data, kTagsBox, Tag.fromJson);
    final suites = _decode(data, kSuitesBox, Suite.fromJson);
    final reminders = _decode(data, kRemindersBox, Reminder.fromJson);
    final categories = _decode(data, kCategoriesBox, Category.fromJson);
    final dailyBags = _canonicalizeDailyBags(
      _decodeDailyBags(data, suites, items),
    );
    final settings = _decode(data, kSettingsBox, AppSettings.fromJson);
    if (settings.length > 1) {
      throw const FormatException('Backup contains multiple settings records');
    }
    _normalizeSettings(settings, items);
    _normalizeSuites(suites, settings);
    _validateReferences(
      spaces,
      locations,
      items,
      images,
      tags,
      suites,
      reminders,
      categories,
      dailyBags,
      settings,
    );
    final archiveImages = <String, List<int>>{};
    for (final entry in imageEntries) {
      final name = p.basename(entry.name);
      if (archiveImages.containsKey(name)) {
        throw const FormatException('Backup contains duplicate image names');
      }
      archiveImages[name] = entry.bytes;
    }
    _validateReferencedImages(
      spaces,
      locations,
      images,
      settings,
      archiveImages,
    );
  }

  Future<void> _restorePreviousValues(
    Map<String, List<Map<String, dynamic>>> previousValues,
  ) async {
    Future<void> restore<T>(
      String boxName,
      T Function(Map<String, dynamic>) fromJson, {
      bool useSingleton = false,
    }) async {
      final box = Hive.box<T>(boxName);
      await box.clear();
      for (final json in previousValues[boxName]!) {
        final value = fromJson(json);
        await box.put(
          useSingleton ? 'singleton' : (value as dynamic).id,
          value,
        );
      }
    }

    await restore<Space>(kSpacesBox, Space.fromJson);
    await restore<Location>(kLocationsBox, Location.fromJson);
    await restore<Item>(kItemsBox, Item.fromJson);
    await restore<ItemImage>(kItemImagesBox, ItemImage.fromJson);
    await restore<Tag>(kTagsBox, Tag.fromJson);
    await restore<Suite>(kSuitesBox, Suite.fromJson);
    await restore<Reminder>(kRemindersBox, Reminder.fromJson);
    await restore<Category>(kCategoriesBox, Category.fromJson);
    await restore<DailySuitePlan>(kDailySuitePlansBox, DailySuitePlan.fromJson);
    await restore<AppSettings>(
      kSettingsBox,
      AppSettings.fromJson,
      useSingleton: true,
    );
  }
}

typedef _DecodedBackupArchive = ({
  int dataJsonCount,
  Uint8List? dataJsonBytes,
  List<({String name, Uint8List bytes})> imageEntries,
});

Uint8List? _encodeBackupArchive(
  List<({String name, Uint8List bytes})> entries,
) {
  final archive = Archive();
  for (final entry in entries) {
    archive.addFile(ArchiveFile(entry.name, entry.bytes.length, entry.bytes));
  }
  final encoded = ZipEncoder().encode(archive);
  return encoded == null ? null : Uint8List.fromList(encoded);
}

_DecodedBackupArchive _decodeAndValidateBackupArchive(
  Uint8List bytes, {
  required int maxEntries,
  required int maxDataJsonBytes,
  required int maxImageBytes,
  required int maxUncompressedBytes,
}) {
  final archive = ZipDecoder().decodeBytes(bytes);
  if (archive.files.length > maxEntries) {
    throw const FormatException('Backup contains too many files');
  }
  var totalSize = 0;
  var dataJsonCount = 0;
  Uint8List? dataJsonBytes;
  final imageEntries = <({String name, Uint8List bytes})>[];
  for (final file in archive.files) {
    if (!file.isFile || file.size < 0) {
      throw const FormatException('Backup contains an invalid entry');
    }
    totalSize += file.size;
    if (file.name == 'data.json' && file.size > maxDataJsonBytes) {
      throw const FormatException('Backup data is too large');
    }
    if (file.name.startsWith('images/') && file.size > maxImageBytes) {
      throw const FormatException('Backup image is too large');
    }
    if (totalSize > maxUncompressedBytes) {
      throw const FormatException('Backup expands to too much data');
    }
    if (file.name == 'data.json') {
      dataJsonCount++;
      dataJsonBytes ??= Uint8List.fromList(file.content as List<int>);
    } else if (file.name.startsWith('images/') && file.size > 0) {
      imageEntries.add((
        name: file.name,
        bytes: Uint8List.fromList(file.content as List<int>),
      ));
    }
  }
  return (
    dataJsonCount: dataJsonCount,
    dataJsonBytes: dataJsonBytes,
    imageEntries: imageEntries,
  );
}
