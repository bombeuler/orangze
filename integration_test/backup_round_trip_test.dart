import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:orangze/core/constants/hive_constants.dart';
import 'package:orangze/core/utils/image_utils.dart';
import 'package:orangze/data/models/app_settings.dart';
import 'package:orangze/data/models/category.dart';
import 'package:orangze/data/models/daily_suite_plan.dart';
import 'package:orangze/data/models/item.dart';
import 'package:orangze/data/models/item_image.dart';
import 'package:orangze/data/models/location.dart';
import 'package:orangze/data/models/reminder.dart';
import 'package:orangze/data/models/space.dart';
import 'package:orangze/data/models/suite.dart';
import 'package:orangze/data/models/tag.dart';
import 'package:orangze/data/services/backup_service.dart';
import 'package:orangze/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('round-trips complete fake data through an Android backup', (
    tester,
  ) async {
    await app.main();
    await tester.pumpAndSettle();

    final tempDirectory = await getTemporaryDirectory();
    final baselinePath = p.join(tempDirectory.path, 'orangze_baseline.orangze');
    final roundTripPath = p.join(
      tempDirectory.path,
      'orangze_round_trip.orangze',
    );
    final service = BackupService();
    final baseline = await service.export(filePath: baselinePath);
    expect(baseline.success, isTrue, reason: baseline.message);

    try {
      await _clearDataAndImages();
      final imagePaths = await _writeFakeData();

      final exported = await service.export(filePath: roundTripPath);
      expect(exported.success, isTrue, reason: exported.message);
      expect(await File(roundTripPath).exists(), isTrue);

      final preview = await service.preview(roundTripPath);
      expect(preview, isNotNull);
      expect(preview!.spaceCount, 1);
      expect(preview.locationCount, 2);
      expect(preview.itemCount, 2);
      expect(preview.imageCount, 4);
      expect(preview.tagCount, 1);
      expect(preview.suiteCount, 1);
      expect(preview.reminderCount, 1);

      final archive = ZipDecoder().decodeBytes(
        await File(roundTripPath).readAsBytes(),
      );
      final data =
          jsonDecode(
                utf8.decode(
                  archive.findFile('data.json')!.content as List<int>,
                ),
              )
              as Map<String, dynamic>;
      expect(data['version'], '1.0.0');
      expect(data['dailyBagPlans'], hasLength(1));
      expect(data['dailySuitePlans'], isNull);
      expect(
        archive.files.where((file) => file.name.startsWith('images/')),
        hasLength(4),
      );

      await _clearDataAndImages();
      await Hive.box<Space>(kSpacesBox).put(
        'interference',
        Space(id: 'interference', name: 'Must disappear', icon: 0, color: 0),
      );

      final imported = await service.import(filePath: roundTripPath);
      expect(imported.success, isTrue, reason: imported.message);

      expect(Hive.box<Space>(kSpacesBox).containsKey('interference'), isFalse);
      expect(Hive.box<Space>(kSpacesBox).get('space')!.name, 'Test Home');
      final child = Hive.box<Location>(kLocationsBox).get('child')!;
      expect(child.parentId, isNull);
      expect(
        Hive.box<Category>(kCategoriesBox).get('sub-category')!.parentId,
        'category',
      );
      expect(Hive.box<Item>(kItemsBox).get('item-a')!.tags, ['tag']);
      expect(Hive.box<Item>(kItemsBox).get('item-b')!.identity, 'Family');
      expect(Hive.box<Suite>(kSuitesBox).get('suite')!.memberItemIds, [
        'item-a',
      ]);
      expect(
        Hive.box<Reminder>(kRemindersBox).get('reminder')!.itemId,
        'item-a',
      );
      expect(
        Hive.box<DailySuitePlan>(
          kDailySuitePlansBox,
        ).get('Me\u00002026-07-20')!.itemIds,
        ['item-a'],
      );

      final settings = Hive.box<AppSettings>(kSettingsBox).get('singleton')!;
      expect(settings.identities, ['Me', 'Family']);
      expect(settings.activeIdentity, 'Me');
      expect(settings.themeColorIndex, 8);
      expect(settings.identityThemeColorIndexes, [8, 2]);
      await _expectBytes(Hive.box<Space>(kSpacesBox).get('space')!.photoPath!, [
        1,
        2,
      ]);
      await _expectBytes(
        Hive.box<Location>(kLocationsBox).get('root')!.photoPath!,
        [3, 4],
      );
      await _expectBytes(
        Hive.box<ItemImage>(kItemImagesBox).get('item-image')!.filePath,
        [5, 6],
      );
      await _expectBytes(settings.identityAvatars.first!, [7, 8]);

      expect(
        imagePaths.values.every((path) => !File(path).existsSync()),
        isTrue,
      );
    } finally {
      await _clearDataAndImages();
      final restored = await service.import(filePath: baselinePath);
      expect(restored.success, isTrue, reason: restored.message);
      await File(baselinePath).delete();
      await File(roundTripPath).delete();
    }
  });
}

Future<Map<String, String>> _writeFakeData() async {
  final imageDirectory = await getImageDirectoryPath();
  Future<String> image(String name, List<int> bytes) async {
    final path = p.join(imageDirectory, name);
    await File(path).writeAsBytes(bytes);
    return path;
  }

  final paths = {
    'space': await image('backup_test_space.jpg', [1, 2]),
    'location': await image('backup_test_location.jpg', [3, 4]),
    'item': await image('backup_test_item.jpg', [5, 6]),
    'avatar': await image('backup_test_avatar.jpg', [7, 8]),
  };
  await Hive.box<Space>(kSpacesBox).put(
    'space',
    Space(
      id: 'space',
      name: 'Test Home',
      icon: 1,
      color: 2,
      photoPath: paths['space'],
    ),
  );
  await Hive.box<Location>(kLocationsBox).putAll({
    'root': Location(
      id: 'root',
      spaceId: 'space',
      name: 'Cabinet',
      photoPath: paths['location'],
    ),
    'child': Location(
      id: 'child',
      spaceId: 'space',
      parentId: 'root',
      name: 'Top drawer',
    ),
  });
  await Hive.box<Tag>(
    kTagsBox,
  ).put('tag', Tag(id: 'tag', name: 'Travel', color: 3));
  await Hive.box<Category>(kCategoriesBox).putAll({
    'category': Category(id: 'category', name: 'Electronics'),
    'sub-category': Category(
      id: 'sub-category',
      name: 'Chargers',
      parentId: 'category',
    ),
  });
  await Hive.box<Item>(kItemsBox).putAll({
    'item-a': Item(
      id: 'item-a',
      locationId: 'child',
      name: 'Power bank',
      quantity: 2,
      note: 'Carry-on',
      tags: ['tag'],
      expiryDate: DateTime(2027, 1, 2),
      isFrequent: true,
      identity: 'Me',
      categoryId: 'sub-category',
    ),
    'item-b': Item(
      id: 'item-b',
      locationId: 'root',
      name: 'Family adapter',
      identity: 'Family',
    ),
  });
  await Hive.box<ItemImage>(kItemImagesBox).put(
    'item-image',
    ItemImage(id: 'item-image', itemId: 'item-a', filePath: paths['item']!),
  );
  await Hive.box<Suite>(kSuitesBox).put(
    'suite',
    Suite(
      id: 'suite',
      name: 'Weekend trip',
      identity: 'Me',
      memberItemIds: ['item-a'],
      coverItemId: 'item-a',
    ),
  );
  await Hive.box<Reminder>(kRemindersBox).put(
    'reminder',
    Reminder(
      id: 'reminder',
      itemId: 'item-a',
      title: 'Charge power bank',
      remindAt: DateTime(2026, 7, 19, 20),
    ),
  );
  await Hive.box<DailySuitePlan>(kDailySuitePlansBox).put(
    'Me\u00002026-07-20',
    DailySuitePlan(
      id: 'Me\u00002026-07-20',
      identity: 'Me',
      date: DateTime(2026, 7, 20),
      itemIds: ['item-a'],
    ),
  );
  await Hive.box<AppSettings>(kSettingsBox).put(
    'singleton',
    AppSettings(
      themeMode: 2,
      themeColorIndex: 8,
      defaultSpaceId: 'space',
      lastUsedLocationId: 'child',
      locale: 'en',
      identities: ['Me', 'Family'],
      activeIdentity: 'Me',
      identityAvatars: [paths['avatar'], null],
      identityThemeColorIndexes: [8, 2],
    ),
  );
  return paths;
}

Future<void> _clearDataAndImages() async {
  await Future.wait([
    Hive.box<Space>(kSpacesBox).clear(),
    Hive.box<Location>(kLocationsBox).clear(),
    Hive.box<Item>(kItemsBox).clear(),
    Hive.box<ItemImage>(kItemImagesBox).clear(),
    Hive.box<Tag>(kTagsBox).clear(),
    Hive.box<Suite>(kSuitesBox).clear(),
    Hive.box<Reminder>(kRemindersBox).clear(),
    Hive.box<Category>(kCategoriesBox).clear(),
    Hive.box<AppSettings>(kSettingsBox).clear(),
    Hive.box<DailySuitePlan>(kDailySuitePlansBox).clear(),
  ]);
  for (final file in await listAllImageFiles()) {
    await file.delete();
  }
}

Future<void> _expectBytes(String path, List<int> expected) async {
  expect(await File(path).readAsBytes(), expected);
}
