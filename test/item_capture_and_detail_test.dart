import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:orangze/bloc/category/category_bloc.dart';
import 'package:orangze/bloc/category/category_event.dart';
import 'package:orangze/bloc/item/item_bloc.dart';
import 'package:orangze/bloc/item/item_event.dart';
import 'package:orangze/bloc/location/location_bloc.dart';
import 'package:orangze/bloc/location/location_event.dart';
import 'package:orangze/bloc/quick_record/quick_record_bloc.dart';
import 'package:orangze/bloc/quick_record/quick_record_state.dart';
import 'package:orangze/bloc/reminder/reminder_bloc.dart';
import 'package:orangze/bloc/reminder/reminder_event.dart';
import 'package:orangze/bloc/settings/settings_bloc.dart';
import 'package:orangze/bloc/settings/settings_event.dart';
import 'package:orangze/bloc/space/space_bloc.dart';
import 'package:orangze/bloc/space/space_event.dart';
import 'package:orangze/bloc/suite/suite_bloc.dart';
import 'package:orangze/bloc/suite/suite_event.dart';
import 'package:orangze/bloc/tag/tag_bloc.dart';
import 'package:orangze/bloc/tag/tag_event.dart';
import 'package:orangze/core/constants/hive_constants.dart';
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
import 'package:orangze/data/repositories/category_repository.dart';
import 'package:orangze/data/repositories/daily_suite_plan_repository.dart';
import 'package:orangze/data/repositories/item_image_repository.dart';
import 'package:orangze/data/repositories/item_repository.dart';
import 'package:orangze/data/repositories/location_repository.dart';
import 'package:orangze/data/repositories/reminder_repository.dart';
import 'package:orangze/data/repositories/settings_repository.dart';
import 'package:orangze/data/repositories/space_repository.dart';
import 'package:orangze/data/repositories/suite_repository.dart';
import 'package:orangze/data/repositories/tag_repository.dart';
import 'package:orangze/data/services/image_service.dart';
import 'package:orangze/l10n/l10n.dart';
import 'package:orangze/ui/items/screens/add_edit_item_screen.dart';
import 'package:orangze/ui/items/screens/item_detail_screen.dart';

void main() {
  late Directory tempDirectory;
  late SettingsBloc settingsBloc;
  late SpaceBloc spaceBloc;
  late LocationBloc locationBloc;
  late ItemBloc itemBloc;
  late TagBloc tagBloc;
  late CategoryBloc categoryBloc;
  late SuiteBloc suiteBloc;
  late ReminderBloc reminderBloc;
  late QuickRecordBloc quickRecordBloc;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'orangze_capture_detail_test_',
    );
    Hive.init(tempDirectory.path);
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
    if (!Hive.isAdapterRegistered(kCategoryTypeId)) {
      Hive.registerAdapter(CategoryAdapter());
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
    if (!Hive.isAdapterRegistered(kAppSettingsTypeId)) {
      Hive.registerAdapter(AppSettingsAdapter());
    }
    await Future.wait([
      Hive.openBox<Space>(kSpacesBox),
      Hive.openBox<Location>(kLocationsBox),
      Hive.openBox<Item>(kItemsBox),
      Hive.openBox<ItemImage>(kItemImagesBox),
      Hive.openBox<Tag>(kTagsBox),
      Hive.openBox<Category>(kCategoriesBox),
      Hive.openBox<Suite>(kSuitesBox),
      Hive.openBox<DailySuitePlan>(kDailySuitePlansBox),
      Hive.openBox<Reminder>(kRemindersBox),
      Hive.openBox<AppSettings>(kSettingsBox),
    ]);
  });

  setUp(() async {
    await Future.wait([
      Hive.box<Space>(kSpacesBox).clear(),
      Hive.box<Location>(kLocationsBox).clear(),
      Hive.box<Item>(kItemsBox).clear(),
      Hive.box<ItemImage>(kItemImagesBox).clear(),
      Hive.box<Tag>(kTagsBox).clear(),
      Hive.box<Category>(kCategoriesBox).clear(),
      Hive.box<Suite>(kSuitesBox).clear(),
      Hive.box<DailySuitePlan>(kDailySuitePlansBox).clear(),
      Hive.box<Reminder>(kRemindersBox).clear(),
      Hive.box<AppSettings>(kSettingsBox).clear(),
    ]);
    await Hive.box<AppSettings>(kSettingsBox).put(
      'singleton',
      AppSettings(
        identities: ['Me'],
        activeIdentity: 'Me',
        identityAvatars: [null],
        identityThemeColorIndexes: [0],
        identityItemGridViews: [false],
      ),
    );
    await Hive.box<Space>(kSpacesBox).put(
      'home',
      Space(id: 'home', name: '家', icon: Icons.home.codePoint, color: 1),
    );
    await Hive.box<Location>(kLocationsBox).putAll({
      'loc-1': Location(id: 'loc-1', spaceId: 'home', name: '玄关柜'),
      'loc-2': Location(id: 'loc-2', spaceId: 'home', name: '书桌抽屉'),
    });

    final settingsRepo = SettingsRepository();
    final spaceRepo = SpaceRepository();
    final locationRepo = LocationRepository();
    final itemRepo = ItemRepository();
    final tagRepo = TagRepository();
    final categoryRepo = CategoryRepository();
    final suiteRepo = SuiteRepository();
    final dailyPlanRepo = DailySuitePlanRepository();
    final reminderRepo = ReminderRepository();

    settingsBloc = SettingsBloc(settingsRepo)..add(LoadSettings());
    spaceBloc = SpaceBloc(spaceRepo, locationRepo, itemRepo, settingsRepo)
      ..add(LoadSpaces());
    locationBloc = LocationBloc(locationRepo, itemRepo, settingsRepo)
      ..add(LoadLocations());
    itemBloc = ItemBloc(
      itemRepo,
      locationRepo,
      suiteRepo,
      dailyPlanRepo,
      reminderRepo,
      categoryRepo,
    )..add(LoadItems());
    tagBloc = TagBloc(tagRepo, itemRepo)..add(LoadTags());
    categoryBloc = CategoryBloc(categoryRepo, itemRepo)..add(LoadCategories());
    suiteBloc = SuiteBloc(suiteRepo, itemRepo, dailyPlanRepo, settingsRepo)
      ..add(LoadSuites());
    reminderBloc = ReminderBloc(reminderRepo)..add(LoadReminders());
    quickRecordBloc = QuickRecordBloc(QuickRecordState.initial());
  });

  tearDown(() async {
    await Future.wait([
      settingsBloc.close(),
      spaceBloc.close(),
      locationBloc.close(),
      itemBloc.close(),
      tagBloc.close(),
      categoryBloc.close(),
      suiteBloc.close(),
      reminderBloc.close(),
      quickRecordBloc.close(),
    ]);
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  Widget wrap(Widget child) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: ImageService()),
      RepositoryProvider.value(value: ItemImageRepository()),
      RepositoryProvider.value(value: DailySuitePlanRepository()),
      RepositoryProvider.value(value: TagRepository()),
      RepositoryProvider.value(value: CategoryRepository()),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: settingsBloc),
        BlocProvider.value(value: spaceBloc),
        BlocProvider.value(value: locationBloc),
        BlocProvider.value(value: itemBloc),
        BlocProvider.value(value: tagBloc),
        BlocProvider.value(value: categoryBloc),
        BlocProvider.value(value: suiteBloc),
        BlocProvider.value(value: reminderBloc),
        BlocProvider.value(value: quickRecordBloc),
      ],
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en'), Locale('zh')],
        home: child,
      ),
    ),
  );

  Future<void> settleAsync(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('save and continue keeps location and supports 0-stock items', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const AddEditItemScreen(locationId: 'loc-1')));
    await settleAsync(tester);

    await tester.enterText(
      find.byKey(const ValueKey('item_name_field')),
      '电池',
    );
    await tester.enterText(
      find.byKey(const ValueKey('item_quantity_field')),
      '0',
    );
    await tester.tap(
      find.byKey(const ValueKey('item_save_and_continue_button')),
    );
    await settleAsync(tester);

    final items = Hive.box<Item>(kItemsBox).values.toList();
    expect(items, hasLength(1));
    expect(items.single.name, '电池');
    expect(items.single.quantity, 0);
    expect(items.single.locationId, 'loc-1');
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('item_name_field')))
          .controller!
          .text,
      isEmpty,
    );
  });

  testWidgets('item detail supports -/+ to 0, linked reminder, and duplicate', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await Hive.box<Item>(kItemsBox).put(
        'item-1',
        Item(
          id: 'item-1',
          locationId: 'loc-1',
          name: '隐形眼镜',
          quantity: 1,
          identity: 'Me',
        ),
      );
      itemBloc.add(LoadItems());
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });

    await tester.pumpWidget(wrap(const ItemDetailScreen(itemId: 'item-1')));
    await settleAsync(tester);

    expect(find.text('家 > 玄关柜'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('item_detail_qty_minus')));
    await settleAsync(tester);
    expect(Hive.box<Item>(kItemsBox).get('item-1')!.quantity, 0);
    expect(find.text('缺货'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('item_detail_qty_plus')));
    await settleAsync(tester);
    expect(Hive.box<Item>(kItemsBox).get('item-1')!.quantity, 1);

    await tester.tap(find.byKey(const ValueKey('item_detail_remind_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('item_reminder_save_button')));
    await settleAsync(tester);
    expect(Hive.box<Reminder>(kRemindersBox).values, hasLength(1));
    expect(Hive.box<Reminder>(kRemindersBox).values.single.itemId, 'item-1');

    await tester.tap(find.byKey(const ValueKey('item_detail_more_menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('复制物品'));
    await settleAsync(tester);
    expect(Hive.box<Item>(kItemsBox).values, hasLength(2));
  });
}
