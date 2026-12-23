import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:orangze/bloc/suite/suite_bloc.dart';
import 'package:orangze/bloc/suite/suite_event.dart';
import 'package:orangze/bloc/suite/suite_state.dart';
import 'package:orangze/core/constants/hive_constants.dart';
import 'package:orangze/data/models/app_settings.dart';
import 'package:orangze/data/models/daily_suite_plan.dart';
import 'package:orangze/data/models/item.dart';
import 'package:orangze/data/models/item_image.dart';
import 'package:orangze/data/models/suite.dart';
import 'package:orangze/data/repositories/daily_suite_plan_repository.dart';
import 'package:orangze/data/repositories/item_image_repository.dart';
import 'package:orangze/data/repositories/item_repository.dart';
import 'package:orangze/data/repositories/settings_repository.dart';
import 'package:orangze/data/repositories/suite_repository.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'orangze_suite_test_',
    );
    Hive.init(tempDirectory.path);
    if (!Hive.isAdapterRegistered(kItemTypeId)) {
      Hive.registerAdapter(ItemAdapter());
    }
    if (!Hive.isAdapterRegistered(kItemImageTypeId)) {
      Hive.registerAdapter(ItemImageAdapter());
    }
    if (!Hive.isAdapterRegistered(kSuiteTypeId)) {
      Hive.registerAdapter(SuiteAdapter());
    }
    if (!Hive.isAdapterRegistered(kDailySuitePlanTypeId)) {
      Hive.registerAdapter(DailySuitePlanAdapter());
    }
    if (!Hive.isAdapterRegistered(kAppSettingsTypeId)) {
      Hive.registerAdapter(AppSettingsAdapter());
    }
    await Hive.openBox<Item>(kItemsBox);
    await Hive.openBox<ItemImage>(kItemImagesBox);
    await Hive.openBox<Suite>(kSuitesBox);
    await Hive.openBox<DailySuitePlan>(kDailySuitePlansBox);
    await Hive.openBox<AppSettings>(kSettingsBox);
  });

  setUp(() async {
    await Hive.box<Item>(kItemsBox).clear();
    await Hive.box<ItemImage>(kItemImagesBox).clear();
    await Hive.box<Suite>(kSuitesBox).clear();
    await Hive.box<DailySuitePlan>(kDailySuitePlansBox).clear();
    await Hive.box<AppSettings>(kSettingsBox).clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test(
    'MoveSuiteMembers moves items before emitting SuiteMembersMoved',
    () async {
      await Hive.box<AppSettings>(
        kSettingsBox,
      ).put('singleton', AppSettings(activeIdentity: 'Me', identities: ['Me']));
      await Hive.box<Item>(kItemsBox).putAll({
        'a': Item(id: 'a', locationId: 'loc-1', name: 'A', identity: 'Me'),
        'b': Item(id: 'b', locationId: 'loc-1', name: 'B', identity: 'Me'),
      });
      await Hive.box<Suite>(kSuitesBox).put(
        'suite',
        Suite(
          id: 'suite',
          name: 'Kit',
          identity: 'Me',
          memberItemIds: ['a', 'b'],
        ),
      );
      final bloc = SuiteBloc(
        SuiteRepository(),
        ItemRepository(),
        DailySuitePlanRepository(),
        SettingsRepository(),
      );

      bloc.add(MoveSuiteMembers('suite', 'loc-2'));
      await bloc.stream.firstWhere((state) => state is SuiteMembersMoved);

      expect(Hive.box<Item>(kItemsBox).get('a')!.locationId, 'loc-2');
      expect(Hive.box<Item>(kItemsBox).get('b')!.locationId, 'loc-2');
      await bloc.close();
    },
  );

  test(
    'ItemImageRepository groupByItemId and primaryByItemId respect sortOrder',
    () async {
      await Hive.box<ItemImage>(kItemImagesBox).putAll({
        'img-2': ItemImage(
          id: 'img-2',
          itemId: 'item-1',
          filePath: '/second.jpg',
          sortOrder: 2,
        ),
        'img-0': ItemImage(
          id: 'img-0',
          itemId: 'item-1',
          filePath: '/first.jpg',
          sortOrder: 0,
        ),
        'img-1': ItemImage(
          id: 'img-1',
          itemId: 'item-1',
          filePath: '/middle.jpg',
          sortOrder: 1,
        ),
      });

      final repo = ItemImageRepository();
      final grouped = repo.groupByItemId();
      final primary = repo.primaryByItemId();

      expect(grouped['item-1']!.map((e) => e.id).toList(), [
        'img-0',
        'img-1',
        'img-2',
      ]);
      expect(primary['item-1']!.id, 'img-0');
    },
  );
}
