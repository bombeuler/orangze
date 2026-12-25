import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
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
import 'package:orangze/ui/profile/screens/suites_hub_screen.dart';

void main() {
  late Directory tempDirectory;
  late SettingsBloc settingsBloc;
  late SpaceBloc spaceBloc;
  late LocationBloc locationBloc;
  late ItemBloc itemBloc;
  late SuiteBloc suiteBloc;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'orangze_suites_hub_test_',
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
    await Hive.box<Space>(kSpacesBox).put(
      'home',
      Space(id: 'home', name: '家', icon: Icons.home.codePoint, color: 1),
    );
    await Hive.box<Location>(kLocationsBox).put(
      'desk',
      Location(id: 'desk', spaceId: 'home', name: '书桌'),
    );
    await Hive.box<Item>(kItemsBox).putAll({
      'charger': Item(
        id: 'charger',
        locationId: 'desk',
        name: '充电器',
        identity: 'Me',
      ),
      'bottle': Item(
        id: 'bottle',
        locationId: 'desk',
        name: '水杯',
        identity: 'Me',
      ),
    });

    final settingsRepo = SettingsRepository();
    final spaceRepo = SpaceRepository();
    final locationRepo = LocationRepository();
    final itemRepo = ItemRepository();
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
    suiteBloc = SuiteBloc(suiteRepo, itemRepo, dailyPlanRepo, settingsRepo)
      ..add(LoadSuites());
  });

  tearDown(() async {
    await Future.wait([
      settingsBloc.close(),
      spaceBloc.close(),
      locationBloc.close(),
      itemBloc.close(),
      suiteBloc.close(),
    ]);
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  Widget buildSubject() => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: ItemImageRepository()),
      RepositoryProvider.value(value: DailySuitePlanRepository()),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: settingsBloc),
        BlocProvider.value(value: spaceBloc),
        BlocProvider.value(value: locationBloc),
        BlocProvider.value(value: itemBloc),
        BlocProvider.value(value: suiteBloc),
      ],
      child: const MaterialApp(
        locale: Locale('zh'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: [Locale('en'), Locale('zh')],
        home: SuitesHubScreen(),
      ),
    ),
  );

  Future<void> settleAsync(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('supports copying yesterday, packing checkboxes, and reset', (
    tester,
  ) async {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    await tester.runAsync(
      () => DailySuitePlanRepository().setItemsForDate('Me', yesterday, [
        'charger',
        'bottle',
      ]),
    );

    await tester.pumpWidget(buildSubject());
    await settleAsync(tester);

    // Empty today shows copy-yesterday button
    expect(
      find.byKey(const ValueKey('daily_bag_copy_yesterday_button')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('daily_bag_copy_yesterday_button')),
    );
    await settleAsync(tester);

    expect(find.text('已装包 0/2'), findsOneWidget);

    // Check one item off
    await tester.tap(find.byKey(const ValueKey('daily_bag_check_charger')));
    await settleAsync(tester);
    expect(find.text('已装包 1/2'), findsOneWidget);

    // Reset checks
    await tester.tap(
      find.byKey(const ValueKey('daily_bag_reset_checks_button')),
    );
    await settleAsync(tester);
    expect(find.text('已装包 0/2'), findsOneWidget);
  });

  testWidgets('renders 2-column daily packing and suite grid on wide desktop', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.runAsync(() async {
      await Hive.box<Suite>(kSuitesBox).put(
        'commute',
        Suite(
          id: 'commute',
          name: '通勤套装',
          memberItemIds: ['charger', 'bottle'],
          identity: 'Me',
        ),
      );
      await DailySuitePlanRepository().setItemsForDate('Me', DateTime.now(), [
        'charger',
        'bottle',
      ]);
    });
    suiteBloc.add(LoadSuites());

    await tester.pumpWidget(buildSubject());
    await settleAsync(tester);

    expect(
      find.byKey(const ValueKey('daily_plan_desktop_sidebar')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('daily_plan_desktop_list')),
      findsOneWidget,
    );
    expect(find.text('已装包 0/2'), findsOneWidget);

    await tester.tap(find.text('套装库'));
    await settleAsync(tester);

    expect(
      find.byKey(const ValueKey('suite_library_desktop_grid')),
      findsOneWidget,
    );
    expect(find.text('通勤套装'), findsOneWidget);
  });
}
