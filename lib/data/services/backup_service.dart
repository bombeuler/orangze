import 'dart:convert';
import 'dart:io';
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
  Future<BackupResult> export({
    void Function(String step, double progress)? onProgress,
  }) async {
    try {
      onProgress?.call('Collecting data...', 0.0);

      final data = {
        'version': '1.0.0',
        'exportedAt': DateTime.now().toIso8601String(),
        'spaces': Hive.box<Space>(kSpacesBox).values.map((e) => e.toJson()).toList(),
        'locations': Hive.box<Location>(kLocationsBox).values.map((e) => e.toJson()).toList(),
        'items': Hive.box<Item>(kItemsBox).values.map((e) => e.toJson()).toList(),
        'itemImages': Hive.box<ItemImage>(kItemImagesBox).values.map((e) => e.toJson()).toList(),
        'tags': Hive.box<Tag>(kTagsBox).values.map((e) => e.toJson()).toList(),
        'suites': Hive.box<Suite>(kSuitesBox).values.map((e) => e.toJson()).toList(),
        'reminders': Hive.box<Reminder>(kRemindersBox).values.map((e) => e.toJson()).toList(),
        'settings': Hive.box<AppSettings>(kSettingsBox).values.map((e) => e.toJson()).toList(),
      };

      onProgress?.call('Serializing...', 0.15);
      final jsonBytes = utf8.encode(const JsonEncoder.withIndent('  ').convert(data));

      onProgress?.call('Collecting images...', 0.25);
      final imageFiles = await listAllImageFiles();
      final archive = Archive();
      archive.addFile(ArchiveFile('data.json', jsonBytes.length, jsonBytes));

      for (var i = 0; i < imageFiles.length; i++) {
        final file = imageFiles[i];
        final fileBytes = await file.readAsBytes();
        archive.addFile(ArchiveFile('images/${p.basename(file.path)}', fileBytes.length, fileBytes));
        onProgress?.call('Packing image ${i + 1}/${imageFiles.length}...',
            0.25 + (0.4 * (i + 1) / (imageFiles.isEmpty ? 1 : imageFiles.length)));
      }

      onProgress?.call('Compressing...', 0.65);
      final zipBytes = ZipEncoder().encode(archive);
      if (zipBytes == null) return const BackupResult(success: false, message: 'Compression failed');

      onProgress?.call('Saving file...', 0.9);
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Backup',
        fileName: 'orangze_backup_${DateTime.now().millisecondsSinceEpoch}.orangze',
        bytes: Uint8List.fromList(zipBytes),
      );
      if (result == null) return const BackupResult(success: false, message: 'Cancelled');

      onProgress?.call('Done', 1.0);
      return BackupResult(success: true, filePath: result);
    } catch (e) {
      return BackupResult(success: false, message: e.toString());
    }
  }

  Future<BackupMeta?> preview(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);
      final dataEntry = archive.findFile('data.json');
      if (dataEntry == null) return null;
      final jsonStr = utf8.decode(dataEntry.content as List<int>);
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      return BackupMeta(
        version: data['version'] ?? '?',
        exportedAt: data['exportedAt'] ?? '?',
        spaceCount: (data['spaces'] as List?)?.length ?? 0,
        locationCount: (data['locations'] as List?)?.length ?? 0,
        itemCount: (data['items'] as List?)?.length ?? 0,
        imageCount: archive.files.where((f) => f.name.startsWith('images/') && f.size > 0).length,
        tagCount: (data['tags'] as List?)?.length ?? 0,
        suiteCount: (data['suites'] as List?)?.length ?? 0,
        reminderCount: (data['reminders'] as List?)?.length ?? 0,
        fileSize: bytes.length,
      );
    } catch (_) {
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
        if (pick == null || pick.files.isEmpty) return const BackupResult(success: false, message: 'Cancelled');
        filePath = pick.files.first.path;
        if (filePath == null) return const BackupResult(success: false, message: 'No file selected');
      }

      final ext = p.extension(filePath).toLowerCase();
      if (ext != '.orangze' && ext != '.zip') {
        return const BackupResult(success: false, message: 'Use .orangze files');
      }

      onProgress?.call('Reading file...', 0.05);
      final bytes = await File(filePath).readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);

      onProgress?.call('Extracting...', 0.1);
      final entry = archive.findFile('data.json');
      if (entry == null) return const BackupResult(success: false, message: 'data.json not found');

      final jsonStr = utf8.decode(entry.content as List<int>);
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;

      final imgEntries = archive.files.where((f) => f.name.startsWith('images/') && f.size > 0).toList();
      onProgress?.call('Restoring ${imgEntries.length} images...', 0.15);
      final imgDir = await getImageDirectoryPath();
      for (final e in imgEntries) {
        await File(p.join(imgDir, p.basename(e.name))).writeAsBytes(e.content as List<int>);
      }

      onProgress?.call('Restoring data...', 0.55);

      Future<void> restore<T>(String boxName, T Function(Map<String, dynamic>) fromJson, {bool useSingleton = false}) async {
        final list = data[boxName];
        if (list == null) return;
        final box = Hive.box<T>(boxName);
        await box.clear();
        for (final m in list as List) {
          final obj = fromJson(m as Map<String, dynamic>);
          if (useSingleton) {
            await box.put('singleton', obj);
          } else {
            await box.put((obj as dynamic).id, obj);
          }
        }
      }

      await restore<Space>(kSpacesBox, Space.fromJson);
      await restore<Location>(kLocationsBox, Location.fromJson);
      await restore<Item>(kItemsBox, Item.fromJson);
      await restore<ItemImage>(kItemImagesBox, ItemImage.fromJson);
      await restore<Tag>(kTagsBox, Tag.fromJson);
      await restore<Suite>(kSuitesBox, Suite.fromJson);
      await restore<Reminder>(kRemindersBox, Reminder.fromJson);
      await restore<AppSettings>(kSettingsBox, AppSettings.fromJson, useSingleton: true);

      onProgress?.call('Done', 1.0);
      return const BackupResult(success: true);
    } catch (e) {
      return BackupResult(success: false, message: e.toString());
    }
  }
}
