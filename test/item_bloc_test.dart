import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:orangze/bloc/item/item_bloc.dart';
import 'package:orangze/bloc/item/item_event.dart';
import 'package:orangze/bloc/item/item_state.dart';
import 'package:orangze/core/constants/hive_constants.dart';
import 'package:orangze/data/models/item.dart';
import 'package:orangze/data/models/item_image.dart';
import 'package:orangze/data/models/location.dart';
import 'package:orangze/data/models/reminder.dart';
import 'package:orangze/data/models/suite.dart';
import 'package:orangze/data/models/daily_suite_plan.dart';
import 'package:orangze/data/models/category.dart';
import 'package:orangze/data/repositories/daily_suite_plan_repository.dart';
import 'package:orangze/data/repositories/item_repository.dart';
import 'package:orangze/data/repositories/location_repository.dart';
import 'package:orangze/data/repositories/suite_repository.dart';
import 'package:orangze/data/repositories/reminder_repository.dart';
import 'package:orangze/data/repositories/category_repository.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp('orangze_item_test_');
    Hive.init(tempDirectory.path);
    if (!Hive.isAdapterRegistered(kItemTypeId)) {
      Hive.registerAdapter(ItemAdapter());
    }
    if (!Hive.isAdapterRegistered(kItemImageTypeId)) {
      Hive.registerAdapter(ItemImageAdapter());
    }
    if (!Hive.isAdapterRegistered(kLocationTypeId)) {
      Hive.registerAdapter(LocationAdapter());
    }
    if (!Hive.isAdapterRegistered(kSuiteTypeId)) {
      Hive.registerAdapter(SuiteAdapter());
    }
    if (!Hive.isAdapterRegistered(kDailySuitePlanTypeId)) {
      Hive.registerAdapter(DailySuitePlanAdapter());
    }
    if (!Hive.isAdapterRegistered(kReminderTypeId)) {
      Hive.registerAdapter(ReminderAdapter());
    }
    if (!Hive.isAdapterRegistered(kCategoryTypeId)) {
      Hive.registerAdapter(CategoryAdapter());
    }
    await Hive.openBox<Item>(kItemsBox);
    await Hive.openBox<ItemImage>(kItemImagesBox);
    await Hive.openBox<Location>(kLocationsBox);
    await Hive.openBox<Suite>(kSuitesBox);
    await Hive.openBox<DailySuitePlan>(kDailySuitePlansBox);
    await Hive.openBox<Reminder>(kRemindersBox);
    await Hive.openBox<Category>(kCategoriesBox);
  });

  setUp(() async {
    await Hive.box<Item>(kItemsBox).clear();
    await Hive.box<ItemImage>(kItemImagesBox).clear();
    await Hive.box<Location>(kLocationsBox).clear();
    await Hive.box<Suite>(kSuitesBox).clear();
    await Hive.box<DailySuitePlan>(kDailySuitePlansBox).clear();
    await Hive.box<Reminder>(kRemindersBox).clear();
    await Hive.box<Category>(kCategoriesBox).clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test('deleting an item clears suite references and image files', () async {
    final imageFile = File('${tempDirectory.path}/item.jpg');
    await imageFile.writeAsBytes([1, 2, 3]);
    await Hive.box<Item>(
      kItemsBox,
    ).put('item', Item(id: 'item', locationId: 'location', name: 'Item'));
    await Hive.box<ItemImage>(kItemImagesBox).put(
      'image',
      ItemImage(id: 'image', itemId: 'item', filePath: imageFile.path),
    );
    await Hive.box<Suite>(kSuitesBox).put(
      'suite',
      Suite(
        id: 'suite',
        name: 'Suite',
        memberItemIds: ['item'],
        coverItemId: 'item',
      ),
    );
    await DailySuitePlanRepository().setItemsForDate(
      'Me',
      DateTime(2026, 7, 13),
      ['item'],
    );
    final bloc = ItemBloc(
      ItemRepository(),
      LocationRepository(),
      SuiteRepository(),
      DailySuitePlanRepository(),
      ReminderRepository(),
    );

    bloc.add(DeleteItem('item'));
    await bloc.stream.firstWhere((state) => state is ItemsLoaded);

    expect(Hive.box<Item>(kItemsBox).containsKey('item'), isFalse);
    expect(Hive.box<ItemImage>(kItemImagesBox).containsKey('image'), isFalse);
    expect(await imageFile.exists(), isFalse);
    final suite = Hive.box<Suite>(kSuitesBox).get('suite')!;
    expect(suite.memberItemIds, isEmpty);
    expect(suite.coverItemId, isNull);
    expect(
      DailySuitePlanRepository().getByDate('Me', DateTime(2026, 7, 13)),
      isNull,
    );
    await bloc.close();
  });

  test('deleting items detaches linked reminders', () async {
    await Hive.box<Item>(
      kItemsBox,
    ).put('item', Item(id: 'item', locationId: 'location', name: 'Item'));
    await Hive.box<Reminder>(kRemindersBox).put(
      'reminder',
      Reminder(
        id: 'reminder',
        itemId: 'item',
        title: 'Use item',
        remindAt: DateTime(2026, 7, 15),
      ),
    );
    final bloc = ItemBloc(
      ItemRepository(),
      LocationRepository(),
      SuiteRepository(),
      DailySuitePlanRepository(),
      ReminderRepository(),
    );

    bloc.add(DeleteItems(['item']));
    await bloc.stream.firstWhere((state) => state is ItemsLoaded);

    expect(Hive.box<Item>(kItemsBox).containsKey('item'), isFalse);
    expect(Hive.box<Reminder>(kRemindersBox).get('reminder')!.itemId, isNull);
    await bloc.close();
  });

  test(
    'moving items rejects a missing destination without changing items',
    () async {
      final item = Item(
        id: 'item',
        locationId: 'source',
        name: 'Item',
        updatedAt: DateTime(2026, 7, 15),
      );
      await Hive.box<Item>(kItemsBox).put(item.id, item);
      final bloc = ItemBloc(
        ItemRepository(),
        LocationRepository(),
        SuiteRepository(),
        DailySuitePlanRepository(),
        ReminderRepository(),
      );

      bloc.add(MoveItems(['item'], 'missing-location'));
      await bloc.stream.firstWhere((state) => state is ItemError);

      final stored = Hive.box<Item>(kItemsBox).get('item')!;
      expect(stored.locationId, 'source');
      expect(stored.updatedAt, DateTime(2026, 7, 15));
      await bloc.close();
    },
  );

  test('moving items only updates items outside the destination', () async {
    await Hive.box<Location>(kLocationsBox).put(
      'destination',
      Location(id: 'destination', spaceId: 'space', name: 'Destination'),
    );
    final unchanged = Item(
      id: 'unchanged',
      locationId: 'destination',
      name: 'Unchanged',
      updatedAt: DateTime(2026, 7, 15),
    );
    await Hive.box<Item>(kItemsBox).put(unchanged.id, unchanged);
    await Hive.box<Item>(
      kItemsBox,
    ).put('move', Item(id: 'move', locationId: 'source', name: 'Move'));
    final bloc = ItemBloc(
      ItemRepository(),
      LocationRepository(),
      SuiteRepository(),
      DailySuitePlanRepository(),
      ReminderRepository(),
    );

    bloc.add(MoveItems(['move', 'unchanged', 'move'], 'destination'));
    await bloc.stream.firstWhere((state) => state is ItemsLoaded);

    expect(Hive.box<Item>(kItemsBox).get('move')!.locationId, 'destination');
    expect(
      Hive.box<Item>(kItemsBox).get('unchanged')!.updatedAt,
      DateTime(2026, 7, 15),
    );
    await bloc.close();
  });

  test('moving items accepts a destination in another space', () async {
    await Hive.box<Location>(kLocationsBox).putAll({
      'source': Location(id: 'source', spaceId: 'home', name: 'Home shelf'),
      'destination': Location(
        id: 'destination',
        spaceId: 'office',
        name: 'Office cabinet',
      ),
    });
    await Hive.box<Item>(
      kItemsBox,
    ).put('item', Item(id: 'item', locationId: 'source', name: 'Notebook'));
    final bloc = ItemBloc(
      ItemRepository(),
      LocationRepository(),
      SuiteRepository(),
      DailySuitePlanRepository(),
      ReminderRepository(),
    );

    bloc.add(MoveItems(['item'], 'destination'));
    await bloc.stream.firstWhere((state) => state is ItemsLoaded);

    expect(Hive.box<Item>(kItemsBox).get('item')!.locationId, 'destination');
    expect(
      Hive.box<Location>(kLocationsBox).get('destination')!.spaceId,
      'office',
    );
    await bloc.close();
  });

  test('categorizing items preserves their locations', () async {
    await Hive.box<Category>(
      kCategoriesBox,
    ).put('electronics', Category(id: 'electronics', name: 'Electronics'));
    await Hive.box<Item>(kItemsBox).putAll({
      'phone': Item(id: 'phone', locationId: 'drawer', name: 'Phone'),
      'cable': Item(
        id: 'cable',
        locationId: 'cabinet',
        name: 'Cable',
        categoryId: 'electronics',
        updatedAt: DateTime(2026, 7, 15),
      ),
    });
    final bloc = ItemBloc(
      ItemRepository(),
      LocationRepository(),
      SuiteRepository(),
      DailySuitePlanRepository(),
      ReminderRepository(),
      CategoryRepository(),
    );

    bloc.add(CategorizeItems(['phone', 'cable', 'phone'], 'electronics'));
    await bloc.stream.firstWhere((state) => state is ItemsLoaded);

    final phone = Hive.box<Item>(kItemsBox).get('phone')!;
    final cable = Hive.box<Item>(kItemsBox).get('cable')!;
    expect(phone.categoryId, 'electronics');
    expect(phone.locationId, 'drawer');
    expect(cable.locationId, 'cabinet');
    expect(cable.updatedAt, DateTime(2026, 7, 15));
    await bloc.close();
  });

  test('categorizing items rejects a missing category', () async {
    final item = Item(
      id: 'item',
      locationId: 'drawer',
      name: 'Item',
      updatedAt: DateTime(2026, 7, 15),
    );
    await Hive.box<Item>(kItemsBox).put(item.id, item);
    final bloc = ItemBloc(
      ItemRepository(),
      LocationRepository(),
      SuiteRepository(),
      DailySuitePlanRepository(),
      ReminderRepository(),
      CategoryRepository(),
    );

    bloc.add(CategorizeItems(['item'], 'missing-category'));
    await bloc.stream.firstWhere((state) => state is ItemError);

    final stored = Hive.box<Item>(kItemsBox).get('item')!;
    expect(stored.categoryId, isNull);
    expect(stored.locationId, 'drawer');
    expect(stored.updatedAt, DateTime(2026, 7, 15));
    await bloc.close();
  });

  test(
    'updating an item identity removes it from previous identity suites',
    () async {
      final item = Item(
        id: 'item',
        locationId: 'drawer',
        name: 'Passport',
        identity: 'Me',
      );
      await Hive.box<Item>(kItemsBox).put(item.id, item);
      await Hive.box<Suite>(kSuitesBox).put(
        'suite',
        Suite(
          id: 'suite',
          name: 'Travel',
          identity: 'Me',
          memberItemIds: ['item'],
          coverItemId: 'item',
        ),
      );
      await DailySuitePlanRepository().setItemsForDate(
        'Me',
        DateTime(2026, 7, 15),
        ['item'],
      );
      final bloc = ItemBloc(
        ItemRepository(),
        LocationRepository(),
        SuiteRepository(),
        DailySuitePlanRepository(),
        ReminderRepository(),
      );

      item.identity = 'Partner';
      bloc.add(UpdateItem(item, previousIdentity: 'Me'));
      await bloc.stream.firstWhere((state) => state is ItemsLoaded);

      final suite = Hive.box<Suite>(kSuitesBox).get('suite')!;
      expect(suite.memberItemIds, isEmpty);
      expect(suite.coverItemId, isNull);
      expect(
        DailySuitePlanRepository().getByDate('Me', DateTime(2026, 7, 15)),
        isNull,
      );
      expect(
        DailySuitePlanRepository()
            .getByDate('Partner', DateTime(2026, 7, 15))
            ?.itemIds,
        ['item'],
      );
      await bloc.close();
    },
  );
}
