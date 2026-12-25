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
import 'package:orangze/l10n/l10n.dart';
import 'package:orangze/ui/home/screens/space_items_screen.dart';
import 'package:orangze/ui/items/screens/item_detail_screen.dart';

void main() {
  late Directory tempDirectory;
  late SettingsBloc settingsBloc;
  late SpaceBloc spaceBloc;
  late LocationBloc locationBloc;
  late ItemBloc itemBloc;
  late CategoryBloc categoryBloc;
  late TagBloc tagBloc;
  late SuiteBloc suiteBloc;
  late ReminderBloc reminderBloc;
  late ItemImageRepository itemImageRepo;
  late DailySuitePlanRepository dailyPlanRepo;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'orangze_desktop_split_test_',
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
    if (!Hive.isAdapterRegistered(kCategoryTypeId)) {
      Hive.registerAdapter(CategoryAdapter());
    }
    if (!Hive.isAdapterRegistered(kTagTypeId)) {
      Hive.registerAdapter(TagAdapter());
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
      Hive.openBox<Category>(kCategoriesBox),
      Hive.openBox<Tag>(kTagsBox),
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
      Hive.box<Category>(kCategoriesBox).clear(),
      Hive.box<Tag>(kTagsBox).clear(),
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
      'study',
      Space(
        id: 'study',
        name: '书房',
        icon: Icons.computer.codePoint,
        color: 0xff0ea5e9,
      ),
    );
    await Hive.box<Location>(kLocationsBox).putAll({
      'drawer': Location(id: 'drawer', spaceId: 'study', name: '上层抽屉'),
      'shelf': Location(id: 'shelf', spaceId: 'study', name: '书架'),
    });
    await Hive.box<Category>(kCategoriesBox).putAll({
      'digital': Category(id: 'digital', name: '数码'),
      'book': Category(id: 'book', name: '书籍'),
    });
    await Hive.box<Item>(kItemsBox).putAll({
      'charger': Item(
        id: 'charger',
        locationId: 'drawer',
        categoryId: 'digital',
        name: '65W 充电器',
        identity: 'Me',
      ),
      'novel': Item(
        id: 'novel',
        locationId: 'shelf',
        categoryId: 'book',
        name: '设计心理学',
        identity: 'Me',
      ),
    });

    final settingsRepo = SettingsRepository();
    final spaceRepo = SpaceRepository();
    final locationRepo = LocationRepository();
    final itemRepo = ItemRepository();
    itemImageRepo = ItemImageRepository();
    final categoryRepo = CategoryRepository();
    final tagRepo = TagRepository();
    final suiteRepo = SuiteRepository();
    dailyPlanRepo = DailySuitePlanRepository();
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
    categoryBloc = CategoryBloc(categoryRepo, itemRepo)..add(LoadCategories());
    tagBloc = TagBloc(tagRepo, itemRepo)..add(LoadTags());
    suiteBloc = SuiteBloc(suiteRepo, itemRepo, dailyPlanRepo, settingsRepo)
      ..add(LoadSuites());
    reminderBloc = ReminderBloc(reminderRepo)..add(LoadReminders());
  });

  tearDown(() async {
    await settingsBloc.close();
    await spaceBloc.close();
    await locationBloc.close();
    await itemBloc.close();
    await categoryBloc.close();
    await tagBloc.close();
    await suiteBloc.close();
    await reminderBloc.close();
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  Widget wrap(Widget home) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: itemImageRepo),
        RepositoryProvider.value(value: dailyPlanRepo),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: settingsBloc),
          BlocProvider.value(value: spaceBloc),
          BlocProvider.value(value: locationBloc),
          BlocProvider.value(value: itemBloc),
          BlocProvider.value(value: categoryBloc),
          BlocProvider.value(value: tagBloc),
          BlocProvider.value(value: suiteBloc),
          BlocProvider.value(value: reminderBloc),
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
          home: home,
        ),
      ),
    );
  }

  testWidgets('SpaceItemsScreen renders left filter sidebar on wide desktop', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(const SpaceItemsScreen(spaceId: 'study')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('space_desktop_sidebar')), findsOneWidget);
    expect(find.text('65W 充电器'), findsOneWidget);
    expect(find.text('设计心理学'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('space_sidebar_location_drawer')));
    await tester.pumpAndSettle();
    expect(find.text('65W 充电器'), findsOneWidget);
    expect(find.text('设计心理学'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('space_sidebar_all_items')));
    await tester.pumpAndSettle();
    expect(find.text('65W 充电器'), findsOneWidget);
    expect(find.text('设计心理学'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('space_sidebar_category_book')));
    await tester.pumpAndSettle();
    expect(find.text('65W 充电器'), findsNothing);
    expect(find.text('设计心理学'), findsOneWidget);
  });

  testWidgets('ItemDetailScreen renders 2-column panes on wide desktop', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(const ItemDetailScreen(itemId: 'charger')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('item_detail_desktop_media_pane')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('item_detail_desktop_info_pane')),
      findsOneWidget,
    );
    expect(find.text('65W 充电器'), findsWidgets);
  });

  testWidgets('ItemDetailScreen keeps single-column layout on compact mobile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(const ItemDetailScreen(itemId: 'charger')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('item_detail_desktop_media_pane')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('item_detail_desktop_info_pane')),
      findsNothing,
    );
  });
}
