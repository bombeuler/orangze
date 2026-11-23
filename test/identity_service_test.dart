import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:orangze/core/constants/hive_constants.dart';
import 'package:orangze/data/models/app_settings.dart';
import 'package:orangze/data/models/item.dart';
import 'package:orangze/data/models/suite.dart';
import 'package:orangze/data/models/daily_suite_plan.dart';
import 'package:orangze/data/repositories/item_repository.dart';
import 'package:orangze/data/repositories/settings_repository.dart';
import 'package:orangze/data/repositories/suite_repository.dart';
import 'package:orangze/data/repositories/daily_suite_plan_repository.dart';
import 'package:orangze/data/services/identity_service.dart';

void main() {
  late Directory tempDirectory;
  late IdentityService service;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'orangze_identity_test_',
    );
    Hive.init(tempDirectory.path);
    Hive.registerAdapter(AppSettingsAdapter());
    Hive.registerAdapter(ItemAdapter());
    Hive.registerAdapter(SuiteAdapter());
    Hive.registerAdapter(DailySuitePlanAdapter());
    await Hive.openBox<AppSettings>(kSettingsBox);
    await Hive.openBox<Item>(kItemsBox);
    await Hive.openBox<Suite>(kSuitesBox);
    await Hive.openBox<DailySuitePlan>(kDailySuitePlansBox);
    service = IdentityService(
      SettingsRepository(),
      ItemRepository(),
      SuiteRepository(),
      DailySuitePlanRepository(),
    );
  });

  setUp(() async {
    await Hive.box<AppSettings>(kSettingsBox).clear();
    await Hive.box<Item>(kItemsBox).clear();
    await Hive.box<Suite>(kSuitesBox).clear();
    await Hive.box<DailySuitePlan>(kDailySuitePlansBox).clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test('renaming an identity migrates its items and active identity', () async {
    await Hive.box<AppSettings>(kSettingsBox).put(
      'singleton',
      AppSettings(
        identities: ['Me', 'Family'],
        activeIdentity: 'Me',
        identityAvatars: [null, null],
      ),
    );
    await Hive.box<Item>(kItemsBox).put(
      'item',
      Item(id: 'item', locationId: 'location', name: 'Item', identity: 'Me'),
    );

    await service.rename('Me', 'Personal');

    expect(service.settings.identities, ['Personal', 'Family']);
    expect(service.settings.activeIdentity, 'Personal');
    expect(Hive.box<Item>(kItemsBox).get('item')!.identity, 'Personal');
  });

  test('keeps theme colors aligned through identity lifecycle', () async {
    await Hive.box<AppSettings>(kSettingsBox).put(
      'singleton',
      AppSettings(
        identities: ['Me', 'Family'],
        activeIdentity: 'Me',
        identityAvatars: [null, null],
        identityThemeColorIndexes: [1, 5],
      ),
    );

    await service.create('Work');
    expect(service.settings.identityThemeColorIndexes, [1, 5, 1]);

    await service.rename('Family', 'Home');
    expect(service.settings.identities, ['Me', 'Home', 'Work']);
    expect(service.settings.identityThemeColorIndexes, [1, 5, 1]);

    await service.delete('Home', 'Me');
    expect(service.settings.identities, ['Me', 'Work']);
    expect(service.settings.identityThemeColorIndexes, [1, 1]);
  });

  test(
    'deleting an identity migrates items and switches active identity',
    () async {
      await Hive.box<AppSettings>(kSettingsBox).put(
        'singleton',
        AppSettings(
          identities: ['Me', 'Family'],
          activeIdentity: 'Me',
          identityAvatars: [null, null],
        ),
      );
      await Hive.box<Item>(kItemsBox).put(
        'item',
        Item(id: 'item', locationId: 'location', name: 'Item', identity: 'Me'),
      );

      await service.delete('Me', 'Family');

      expect(service.settings.identities, ['Family']);
      expect(service.settings.activeIdentity, 'Family');
      expect(Hive.box<Item>(kItemsBox).get('item')!.identity, 'Family');
    },
  );

  test('renaming an identity migrates suites and daily bags', () async {
    await Hive.box<AppSettings>(
      kSettingsBox,
    ).put('singleton', AppSettings(identities: ['Me'], activeIdentity: 'Me'));
    await Hive.box<Suite>(
      kSuitesBox,
    ).put('suite', Suite(id: 'suite', name: 'Work', identity: 'Me'));
    await Hive.box<Item>(kItemsBox).put(
      'item',
      Item(id: 'item', locationId: 'location', name: 'Item', identity: 'Me'),
    );
    await DailySuitePlanRepository().setItemsForDate(
      'Me',
      DateTime(2026, 7, 13),
      ['item'],
    );

    await service.rename('Me', 'Personal');

    expect(Hive.box<Suite>(kSuitesBox).get('suite')!.identity, 'Personal');
    expect(
      DailySuitePlanRepository()
          .getByDate('Personal', DateTime(2026, 7, 13))!
          .itemIds,
      ['item'],
    );
  });

  test(
    'normalizes legacy avatar lists while preserving avatar alignment',
    () async {
      await Hive.box<AppSettings>(kSettingsBox).put(
        'singleton',
        AppSettings(
          identities: ['  Me  ', 'Me', 'Family'],
          identityAvatars: ['me.jpg', 'duplicate.jpg', 'family.jpg'],
        ),
      );

      final settings = SettingsRepository().get()!;

      expect(settings.identities, ['Me', 'Family']);
      expect(settings.identityAvatars, ['me.jpg', 'family.jpg']);
      expect(settings.activeIdentity, 'Me');
    },
  );
}
