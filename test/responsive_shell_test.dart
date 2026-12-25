import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:orangze/bloc/category/category_bloc.dart';
import 'package:orangze/bloc/category/category_event.dart';
import 'package:orangze/bloc/item/item_bloc.dart';
import 'package:orangze/bloc/item/item_event.dart';
import 'package:orangze/bloc/location/location_bloc.dart';
import 'package:orangze/bloc/location/location_event.dart';
import 'package:orangze/bloc/settings/settings_bloc.dart';
import 'package:orangze/bloc/settings/settings_event.dart';
import 'package:orangze/bloc/space/space_bloc.dart';
import 'package:orangze/bloc/space/space_event.dart';
import 'package:orangze/bloc/suite/suite_bloc.dart';
import 'package:orangze/bloc/suite/suite_event.dart';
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
import 'package:orangze/data/repositories/category_repository.dart';
import 'package:orangze/data/repositories/daily_suite_plan_repository.dart';
import 'package:orangze/data/repositories/item_image_repository.dart';
import 'package:orangze/data/repositories/item_repository.dart';
import 'package:orangze/data/repositories/location_repository.dart';
import 'package:orangze/data/repositories/reminder_repository.dart';
import 'package:orangze/data/repositories/settings_repository.dart';
import 'package:orangze/data/repositories/space_repository.dart';
import 'package:orangze/data/repositories/suite_repository.dart';
import 'package:orangze/l10n/l10n.dart';
import 'package:orangze/ui/home/screens/spaces_list_screen.dart';
import 'package:orangze/ui/shell/main_shell.dart';

void main() {
  late Directory tempDirectory;
  late SettingsBloc settingsBloc;
  late SpaceBloc spaceBloc;
  late LocationBloc locationBloc;
  late ItemBloc itemBloc;
  late CategoryBloc categoryBloc;
  late SuiteBloc suiteBloc;
  late ItemImageRepository itemImageRepo;
  late DailySuitePlanRepository dailyPlanRepo;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'orangze_responsive_shell_test_',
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
    await Hive.box<Space>(kSpacesBox).putAll({
      'home': Space(id: 'home', name: '卧室', icon: Icons.home.codePoint, color: 0xff4f46e5),
      'office': Space(id: 'office', name: '书房', icon: Icons.work.codePoint, color: 0xff0ea5e9),
    });
    await Hive.box<Location>(kLocationsBox).put(
      'desk',
      Location(id: 'desk', spaceId: 'home', name: '书桌抽屉'),
    );
    await Hive.box<Item>(kItemsBox).put(
      'charger',
      Item(
        id: 'charger',
        locationId: 'desk',
        name: '65W 充电器',
        identity: 'Me',
        isFrequent: true,
      ),
    );

    final settingsRepo = SettingsRepository();
    final spaceRepo = SpaceRepository();
    final locationRepo = LocationRepository();
    final itemRepo = ItemRepository();
    itemImageRepo = ItemImageRepository();
    final categoryRepo = CategoryRepository();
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
    suiteBloc = SuiteBloc(suiteRepo, itemRepo, dailyPlanRepo, settingsRepo)
      ..add(LoadSuites());
  });

  tearDown(() async {
    await settingsBloc.close();
    await spaceBloc.close();
    await locationBloc.close();
    await itemBloc.close();
    await categoryBloc.close();
    await suiteBloc.close();
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  Widget buildApp() {
    final router = GoRouter(
      initialLocation: '/spaces',
      routes: [
        ShellRoute(
          builder: (context, state, child) => MainShell(child: child),
          routes: [
            GoRoute(
              path: '/spaces',
              builder: (_, _) => const SpacesListScreen(),
            ),
            GoRoute(
              path: '/suites',
              builder: (_, _) => const Center(child: Text('Suites Placeholder')),
            ),
            GoRoute(
              path: '/items',
              builder: (_, _) => const Center(child: Text('Items Placeholder')),
            ),
            GoRoute(
              path: '/profile',
              builder: (_, _) =>
                  const Center(child: Text('Profile Placeholder')),
            ),
          ],
        ),
        GoRoute(
          path: '/items/add',
          builder: (_, _) => const Scaffold(body: Text('Add Item Placeholder')),
        ),
      ],
    );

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
          BlocProvider.value(value: suiteBloc),
        ],
        child: MaterialApp.router(
          locale: const Locale('zh'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('zh')],
          routerConfig: router,
        ),
      ),
    );
  }

  testWidgets('compact width (<680) uses bottom NavigationBar and FAB', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byKey(const ValueKey('desktop_navigation_rail')), findsNothing);
    expect(
      find.byKey(const ValueKey('desktop_expanded_sidebar')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('home_add_item_fab')), findsOneWidget);
    expect(find.byKey(const ValueKey('home_spaces_grid')), findsNothing);
  });

  testWidgets('medium width (680-1079) uses NavigationRail and grids', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(840, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsNothing);
    expect(
      find.byKey(const ValueKey('desktop_navigation_rail')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('rail_add_item_button')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('home_add_item_fab')), findsNothing);
    expect(find.byKey(const ValueKey('home_spaces_grid')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('home_frequent_items_grid')),
      findsOneWidget,
    );
  });

  testWidgets(
    'expanded width (>=1080) uses expanded sidebar, grids, hides FAB, and switches tabs',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsNothing);
      expect(
        find.byKey(const ValueKey('desktop_expanded_sidebar')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('sidebar_add_item_button')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('home_add_item_fab')), findsNothing);
      expect(find.byKey(const ValueKey('home_spaces_grid')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('home_frequent_items_grid')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('items_tab')));
      await tester.pumpAndSettle();
      expect(find.text('Items Placeholder'), findsOneWidget);
    },
  );
}
