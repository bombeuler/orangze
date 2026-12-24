import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:orangze/core/constants/hive_constants.dart';
import 'package:orangze/core/utils/image_utils.dart';
import 'package:orangze/data/models/app_settings.dart';
import 'package:orangze/data/models/category.dart';
import 'package:orangze/data/models/item.dart';
import 'package:orangze/data/models/item_image.dart';
import 'package:orangze/data/models/location.dart';
import 'package:orangze/data/models/reminder.dart';
import 'package:orangze/data/models/daily_suite_plan.dart';
import 'package:orangze/data/models/space.dart';
import 'package:orangze/data/models/suite.dart';
import 'package:orangze/data/models/tag.dart';
import 'package:orangze/data/services/backup_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'orangze_backup_test_',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => tempDirectory.path,
        );
    Hive.init(tempDirectory.path);
    _registerAdapters();
    await Future.wait([
      Hive.openBox<Space>(kSpacesBox),
      Hive.openBox<Location>(kLocationsBox),
      Hive.openBox<Item>(kItemsBox),
      Hive.openBox<ItemImage>(kItemImagesBox),
      Hive.openBox<Tag>(kTagsBox),
      Hive.openBox<Suite>(kSuitesBox),
      Hive.openBox<Reminder>(kRemindersBox),
      Hive.openBox<AppSettings>(kSettingsBox),
      Hive.openBox<Category>(kCategoriesBox),
      Hive.openBox<DailySuitePlan>(kDailySuitePlansBox),
    ]);
  });

  setUp(() async {
    await Hive.box<Space>(kSpacesBox).clear();
    await Hive.box<Location>(kLocationsBox).clear();
    await Hive.box<Item>(kItemsBox).clear();
    await Hive.box<ItemImage>(kItemImagesBox).clear();
    await Hive.box<Tag>(kTagsBox).clear();
    await Hive.box<Suite>(kSuitesBox).clear();
    await Hive.box<Reminder>(kRemindersBox).clear();
    await Hive.box<AppSettings>(kSettingsBox).clear();
    await Hive.box<Category>(kCategoriesBox).clear();
    await Hive.box<DailySuitePlan>(kDailySuitePlansBox).clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test('imports referenced photos into device-local paths', () async {
    final backup = await _writeBackup(
      {
        'version': '1.0.0',
        'spaces': [
          Space(
            id: 'space',
            name: 'Space',
            icon: 1,
            color: 2,
            photoPath: '/old/space.jpg',
          ).toJson(),
        ],
        'locations': [
          Location(
            id: 'location',
            spaceId: 'space',
            name: 'Location',
            photoPath: '/old/location.jpg',
          ).toJson(),
        ],
        'items': [
          Item(id: 'item', locationId: 'location', name: 'Item').toJson(),
        ],
        'itemImages': [
          ItemImage(
            id: 'image',
            itemId: 'item',
            filePath: '/old/item.jpg',
          ).toJson(),
        ],
        'tags': [],
        'suites': [],
        'reminders': [],
        'categories': [],
        'settings': [AppSettings(defaultSpaceId: 'space').toJson()],
      },
      {
        'space.jpg': [1],
        'location.jpg': [2],
        'item.jpg': [3],
      },
    );

    final result = await BackupService().import(filePath: backup.path);

    expect(result.success, isTrue);
    final photoPaths = [
      Hive.box<Space>(kSpacesBox).get('space')!.photoPath!,
      Hive.box<Location>(kLocationsBox).get('location')!.photoPath!,
      Hive.box<ItemImage>(kItemImagesBox).get('image')!.filePath,
    ];
    expect(
      photoPaths.every((path) => path.startsWith(tempDirectory.path)),
      isTrue,
    );
    expect(await File(photoPaths[0]).readAsBytes(), [1]);
    expect(await File(photoPaths[1]).readAsBytes(), [2]);
    expect(await File(photoPaths[2]).readAsBytes(), [3]);
  });

  test('imports identity avatars into device-local paths', () async {
    final settings = AppSettings(
      identities: ['Me', 'Family'],
      identityAvatars: ['identity_avatar_0.jpg', null],
    );
    final backup = await _writeBackup(
      {
        ..._validBackupData(),
        'settings': [settings.toJson()],
      },
      {
        'identity_avatar_0.jpg': [4, 5],
      },
    );

    final result = await BackupService().import(filePath: backup.path);

    expect(result.success, isTrue);
    final avatar = Hive.box<AppSettings>(
      kSettingsBox,
    ).get('singleton')!.identityAvatars.first!;
    expect(avatar.startsWith(tempDirectory.path), isTrue);
    expect(await File(avatar).readAsBytes(), [4, 5]);
  });

  test('migrates legacy backup theme color to every identity', () async {
    final backup = await _writeBackup({
      ..._validBackupData(),
      'settings': [
        AppSettings(
          identities: ['Me', 'Family'],
          activeIdentity: 'Family',
          identityAvatars: [null, null],
          themeColorIndex: 8,
        ).toJson()..remove('identityThemeColorIndexes'),
      ],
    }, {});

    final result = await BackupService().import(filePath: backup.path);

    expect(result.success, isTrue);
    expect(
      Hive.box<AppSettings>(
        kSettingsBox,
      ).get('singleton')!.identityThemeColorIndexes,
      [8, 8],
    );
  });

  test(
    'converts legacy daily suite plans into item-based daily bags',
    () async {
      final item = Item(
        id: 'item',
        locationId: 'location',
        name: 'Item',
        identity: 'Me',
      );
      final suite = Suite(
        id: 'suite',
        name: 'Work',
        identity: 'Me',
        memberItemIds: ['item'],
      );
      final data = {
        ..._validBackupData(),
        'items': [item.toJson()],
        'suites': [suite.toJson()],
        'settings': [
          AppSettings(identities: ['Me'], activeIdentity: 'Me').toJson(),
        ],
        'dailySuitePlans': [
          {
            'id': 'Me\u00002026-07-13',
            'identity': 'Me',
            'date': '2026-07-13T00:00:00.000',
            'suiteIds': ['suite'],
          },
        ],
      }..remove('dailyBagPlans');
      final backup = await _writeBackup(data, {});

      final result = await BackupService().import(filePath: backup.path);

      expect(result.success, isTrue);
      expect(
        Hive.box<DailySuitePlan>(
          kDailySuitePlansBox,
        ).get('Me\u00002026-07-13')!.itemIds,
        ['item'],
      );
    },
  );

  test('exports a complete backup to a supplied file path', () async {
    await Hive.box<Space>(
      kSpacesBox,
    ).put('space', Space(id: 'space', name: 'Space', icon: 1, color: 2));
    final destination = File('${tempDirectory.path}/exported.orangze');

    final result = await BackupService().export(filePath: destination.path);

    expect(result.success, isTrue, reason: result.message);
    expect(result.filePath, destination.path);
    final archive = ZipDecoder().decodeBytes(await destination.readAsBytes());
    final data =
        jsonDecode(
              utf8.decode(archive.findFile('data.json')!.content as List<int>),
            )
            as Map<String, dynamic>;
    expect(data['version'], '1.0.0');
    expect(data['spaces'], hasLength(1));
    expect(data['dailyBagPlans'], isEmpty);
  });

  test('rejects an oversized serialized data file before saving', () async {
    await Hive.box<Item>(kItemsBox).put(
      'large',
      Item(
        id: 'large',
        locationId: 'location',
        name: 'Large',
        note: List<String>.filled(6 * 1024 * 1024, 'x').join(),
      ),
    );
    final destination = File('${tempDirectory.path}/too_large.orangze');

    final result = await BackupService().export(filePath: destination.path);

    expect(result.success, isFalse);
    expect(result.message, 'Backup data is too large');
    expect(await destination.exists(), isFalse);
  });

  test(
    'rejects an oversized image before reading it into the archive',
    () async {
      final image = File('${tempDirectory.path}/large.jpg');
      await image.writeAsBytes(List<int>.filled(20 * 1024 * 1024 + 1, 7));
      await Hive.box<ItemImage>(kItemImagesBox).put(
        'image',
        ItemImage(id: 'image', itemId: 'missing-item', filePath: image.path),
      );

      final result = await BackupService().export(
        filePath: '${tempDirectory.path}/too_large_image.orangze',
      );

      expect(result.success, isFalse);
      expect(result.message, 'Backup image is too large');
    },
  );

  test(
    'rejects suites with cross-identity members or invalid covers',
    () async {
      final item = Item(
        id: 'item',
        locationId: 'location',
        name: 'Item',
        identity: 'Me',
      );
      final backup = await _writeBackup({
        ..._validBackupData(),
        'items': [item.toJson()],
        'settings': [
          AppSettings(identities: ['Me'], activeIdentity: 'Me').toJson(),
        ],
        'suites': [
          Suite(
            id: 'suite',
            name: 'Invalid',
            identity: 'Me',
            memberItemIds: ['item'],
            coverItemId: 'missing-member',
          ).toJson(),
        ],
      }, {});

      final result = await BackupService().import(filePath: backup.path);

      expect(result.success, isFalse);
      expect(Hive.box<Suite>(kSuitesBox), isEmpty);
    },
  );

  test('rejects unsafe IDs before restoring files', () async {
    final backup = await _writeBackup({
      ..._validBackupData(),
      'spaces': [
        Space(id: '../outside', name: 'Unsafe', icon: 1, color: 2).toJson(),
      ],
      'locations': [
        Location(
          id: 'location',
          spaceId: '../outside',
          name: 'Location',
        ).toJson(),
      ],
    }, {});

    final result = await BackupService().import(filePath: backup.path);

    expect(result.success, isFalse);
    expect(Hive.box<Space>(kSpacesBox), isEmpty);
  });

  test('rejects multiple settings records and invalid preview data', () async {
    final backup = await _writeBackup({
      ..._validBackupData(),
      'settings': [AppSettings().toJson(), AppSettings().toJson()],
    }, {});

    expect(await BackupService().preview(backup.path), isNull);
    final result = await BackupService().import(filePath: backup.path);
    expect(result.success, isFalse);
  });

  test(
    'removes orphaned images after a successful replacement import',
    () async {
      final imageDirectory = Directory(await getImageDirectoryPath());
      await imageDirectory.create(recursive: true);
      final orphan = File('${imageDirectory.path}/orphan.jpg');
      await orphan.writeAsBytes([9]);
      final backup = await _writeBackup(_validBackupData(), {});

      final result = await BackupService().import(filePath: backup.path);

      expect(result.success, isTrue);
      expect(await orphan.exists(), isFalse);
    },
  );

  test('rejects invalid references without replacing existing data', () async {
    await Hive.box<Item>(kItemsBox).put(
      'existing',
      Item(id: 'existing', locationId: 'kept-location', name: 'Keep me'),
    );
    final backup = await _writeBackup({
      'version': '1.0.0',
      'spaces': [],
      'locations': [],
      'items': [
        Item(id: 'invalid', locationId: 'missing', name: 'Invalid').toJson(),
      ],
      'itemImages': [],
      'tags': [],
      'suites': [],
      'reminders': [],
      'categories': [],
      'settings': [],
    }, {});

    final result = await BackupService().import(filePath: backup.path);

    expect(result.success, isFalse);
    expect(Hive.box<Item>(kItemsBox).get('existing')!.name, 'Keep me');
  });

  test('rejects incomplete archives without replacing existing data', () async {
    await Hive.box<Item>(kItemsBox).put(
      'existing',
      Item(id: 'existing', locationId: 'kept-location', name: 'Keep me'),
    );
    final backup = await _writeBackup({
      'version': '1.0.0',
      'exportedAt': '2026-01-01T00:00:00.000Z',
    }, {});

    expect(await BackupService().preview(backup.path), isNull);
    final result = await BackupService().import(filePath: backup.path);

    expect(result.success, isFalse);
    expect(Hive.box<Item>(kItemsBox).get('existing')!.name, 'Keep me');
  });

  test('rejects an archive missing a required data section', () async {
    await Hive.box<Item>(kItemsBox).put(
      'existing',
      Item(id: 'existing', locationId: 'kept-location', name: 'Keep me'),
    );
    final data = _validBackupData()..remove('tags');
    final backup = await _writeBackup(data, {});

    final result = await BackupService().import(filePath: backup.path);

    expect(result.success, isFalse);
    expect(Hive.box<Item>(kItemsBox).get('existing')!.name, 'Keep me');
  });

  test('rejects an item photo missing from the archive', () async {
    final backup = await _writeBackup({
      'version': '1.0.0',
      'spaces': [Space(id: 'space', name: 'Space', icon: 1, color: 2).toJson()],
      'locations': [
        Location(id: 'location', spaceId: 'space', name: 'Location').toJson(),
      ],
      'items': [
        Item(id: 'item', locationId: 'location', name: 'Item').toJson(),
      ],
      'itemImages': [
        ItemImage(
          id: 'image',
          itemId: 'item',
          filePath: '/old/missing.jpg',
        ).toJson(),
      ],
      'tags': [],
      'suites': [],
      'reminders': [],
      'categories': [],
      'settings': [],
    }, {});

    final result = await BackupService().import(filePath: backup.path);

    expect(result.success, isFalse);
    expect(Hive.box<Item>(kItemsBox).isEmpty, isTrue);
  });

  test(
    'ignores legacy location parents but rejects cyclic category parents',
    () async {
      final backup = await _writeBackup({
        'version': '1.0.0',
        'spaces': [
          Space(id: 'space', name: 'Space', icon: 1, color: 2).toJson(),
        ],
        'locations': [
          Location(
            id: 'first',
            spaceId: 'space',
            parentId: 'second',
            name: 'First',
          ).toJson(),
          Location(
            id: 'second',
            spaceId: 'space',
            parentId: 'first',
            name: 'Second',
          ).toJson(),
        ],
        'items': [],
        'itemImages': [],
        'tags': [],
        'suites': [],
        'reminders': [],
        'categories': [
          Category(id: 'parent', name: 'Parent', parentId: 'child').toJson(),
          Category(id: 'child', name: 'Child', parentId: 'parent').toJson(),
        ],
        'settings': [],
      }, {});

      final result = await BackupService().import(filePath: backup.path);

      expect(result.success, isFalse);
      expect(Hive.box<Location>(kLocationsBox), isEmpty);
      expect(Hive.box<Category>(kCategoriesBox), isEmpty);
    },
  );

  test('restores all boxes when a later Hive stage fails', () async {
    await Hive.box<Space>(kSpacesBox).put(
      'existing',
      Space(id: 'existing', name: 'Existing', icon: 1, color: 2),
    );
    final backup = await _writeBackup(_validBackupData(), {});

    final result = await BackupService(
      beforeImportStage: (stage) async {
        if (stage == kItemsBox) throw StateError('simulated Hive failure');
      },
    ).import(filePath: backup.path);

    expect(result.success, isFalse);
    expect(Hive.box<Space>(kSpacesBox).get('existing')!.name, 'Existing');
    expect(Hive.box<Space>(kSpacesBox).containsKey('space'), isFalse);
  });

  test('restores overwritten image bytes when image recovery fails', () async {
    final imageDirectory = Directory(await getImageDirectoryPath());
    await imageDirectory.create(recursive: true);
    final target = File('${imageDirectory.path}/item_image_image.jpg');
    await target.writeAsBytes([9]);
    await Hive.box<Item>(kItemsBox).put(
      'existing',
      Item(id: 'existing', locationId: 'kept-location', name: 'Existing'),
    );
    final data = _validBackupData();
    data['itemImages'] = [
      ItemImage(
        id: 'image',
        itemId: 'item',
        filePath: 'item_image_image.jpg',
      ).toJson(),
    ];
    final backup = await _writeBackup(data, {
      'item_image_image.jpg': [1, 2],
    });

    final result = await BackupService(
      beforeImportStage: (stage) async {
        if (stage == 'image:0') throw StateError('simulated image failure');
      },
    ).import(filePath: backup.path);

    expect(result.success, isFalse);
    expect(await target.readAsBytes(), [9]);
    expect(Hive.box<Item>(kItemsBox).containsKey('existing'), isTrue);
  });

  test('preserves daily bag checkedItemIds across export and import', () async {
    await Hive.box<Space>(kSpacesBox).put(
      'space',
      Space(id: 'space', name: 'Space', icon: 1, color: 2),
    );
    await Hive.box<Location>(kLocationsBox).put(
      'location',
      Location(id: 'location', spaceId: 'space', name: 'Location'),
    );
    await Hive.box<Item>(kItemsBox).putAll({
      'item-1': Item(
        id: 'item-1',
        locationId: 'location',
        name: 'Charger',
        identity: 'Me',
      ),
      'item-2': Item(
        id: 'item-2',
        locationId: 'location',
        name: 'Bottle',
        identity: 'Me',
      ),
    });
    await Hive.box<AppSettings>(kSettingsBox).put(
      'singleton',
      AppSettings(
        defaultSpaceId: 'space',
        identities: ['Me'],
        activeIdentity: 'Me',
      ),
    );
    await Hive.box<DailySuitePlan>(kDailySuitePlansBox).put(
      'Me\u00002026-12-23',
      DailySuitePlan(
        id: 'Me\u00002026-12-23',
        identity: 'Me',
        date: DateTime(2026, 12, 23),
        itemIds: ['item-1', 'item-2'],
        checkedItemIds: ['item-1'],
      ),
    );

    final exportPath = '${tempDirectory.path}/checked_bag.orangze';
    final exported = await BackupService().export(filePath: exportPath);
    expect(exported.success, isTrue);

    await Hive.box<DailySuitePlan>(kDailySuitePlansBox).clear();
    final imported = await BackupService().import(filePath: exportPath);
    expect(imported.success, isTrue);

    final restored = Hive.box<DailySuitePlan>(
      kDailySuitePlansBox,
    ).get('Me\u00002026-12-23')!;
    expect(restored.itemIds, ['item-1', 'item-2']);
    expect(restored.checkedItemIds, ['item-1']);
  });

  test('rejects daily bags whose checkedItemIds are not in itemIds', () async {
    final data = _validBackupData();
    data['items'] = [
      Item(
        id: 'item',
        locationId: 'location',
        name: 'Item',
        identity: 'Me',
      ).toJson(),
    ];
    data['settings'] = [
      AppSettings(
        defaultSpaceId: 'space',
        identities: ['Me'],
        activeIdentity: 'Me',
      ).toJson(),
    ];
    data['dailyBagPlans'] = [
      DailySuitePlan(
        id: 'Me\u00002026-12-23',
        identity: 'Me',
        date: DateTime(2026, 12, 23),
        itemIds: ['item'],
        checkedItemIds: ['not-in-bag'],
      ).toJson(),
    ];
    final backup = await _writeBackup(data, const {});

    final result = await BackupService().import(filePath: backup.path);
    expect(result.success, isFalse);
    expect(result.message, 'Backup contains invalid daily bags');
  });
}

Map<String, dynamic> _validBackupData() => {
  'version': '1.0.0',
  'exportedAt': '2026-01-01T00:00:00.000Z',
  'spaces': [Space(id: 'space', name: 'Space', icon: 1, color: 2).toJson()],
  'locations': [
    Location(id: 'location', spaceId: 'space', name: 'Location').toJson(),
  ],
  'items': [Item(id: 'item', locationId: 'location', name: 'Item').toJson()],
  'itemImages': [],
  'tags': [],
  'suites': [],
  'reminders': [],
  'categories': [],
  'dailyBagPlans': [],
  'settings': [],
};

Future<File> _writeBackup(
  Map<String, dynamic> data,
  Map<String, List<int>> images,
) async {
  data.putIfAbsent('exportedAt', () => '2026-01-01T00:00:00.000Z');
  if (!data.containsKey('dailyBagPlans') &&
      !data.containsKey(kDailySuitePlansBox)) {
    data['dailyBagPlans'] = <dynamic>[];
  }
  final archive = Archive()
    ..addFile(
      ArchiveFile(
        'data.json',
        utf8.encode(jsonEncode(data)).length,
        utf8.encode(jsonEncode(data)),
      ),
    );
  for (final entry in images.entries) {
    archive.addFile(
      ArchiveFile('images/${entry.key}', entry.value.length, entry.value),
    );
  }
  final file = File(
    '${Directory.systemTemp.path}/backup_${DateTime.now().microsecondsSinceEpoch}.orangze',
  );
  await file.writeAsBytes(ZipEncoder().encode(archive));
  return file;
}

void _registerAdapters() {
  if (!Hive.isAdapterRegistered(kSpaceTypeId)) {
    Hive.registerAdapter(SpaceAdapter());
  }
  if (!Hive.isAdapterRegistered(kLocationTypeId)) {
    Hive.registerAdapter(LocationAdapter());
  }
  if (!Hive.isAdapterRegistered(kItemTypeId)) {
    Hive.registerAdapter(ItemAdapter());
  }
  if (!Hive.isAdapterRegistered(kItemImageTypeId)) {
    Hive.registerAdapter(ItemImageAdapter());
  }
  if (!Hive.isAdapterRegistered(kTagTypeId)) {
    Hive.registerAdapter(TagAdapter());
  }
  if (!Hive.isAdapterRegistered(kSuiteTypeId)) {
    Hive.registerAdapter(SuiteAdapter());
  }
  if (!Hive.isAdapterRegistered(kReminderTypeId)) {
    Hive.registerAdapter(ReminderAdapter());
  }
  if (!Hive.isAdapterRegistered(kAppSettingsTypeId)) {
    Hive.registerAdapter(AppSettingsAdapter());
  }
  if (!Hive.isAdapterRegistered(kCategoryTypeId)) {
    Hive.registerAdapter(CategoryAdapter());
  }
  if (!Hive.isAdapterRegistered(kDailySuitePlanTypeId)) {
    Hive.registerAdapter(DailySuitePlanAdapter());
  }
}
