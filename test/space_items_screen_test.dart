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
import 'package:orangze/bloc/settings/settings_bloc.dart';
import 'package:orangze/bloc/settings/settings_event.dart';
import 'package:orangze/bloc/space/space_bloc.dart';
import 'package:orangze/bloc/space/space_event.dart';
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
import 'package:orangze/ui/home/screens/space_items_screen.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'orangze_space_items_test_',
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
      'space-1',
      Space(id: 'space-1', name: '卧室', icon: Icons.bed.codePoint, color: 1),
    );
    await Hive.box<Location>(kLocationsBox).putAll({
      'loc-1': Location(id: 'loc-1', spaceId: 'space-1', name: '衣柜'),
      'loc-2': Location(id: 'loc-2', spaceId: 'space-1', name: '床头柜'),
    });
    await Hive.box<Item>(kItemsBox).putAll({
      'item-1': Item(
        id: 'item-1',
        locationId: 'loc-1',
        name: '羽绒服',
        identity: 'Me',
      ),
      'item-2': Item(
        id: 'item-2',
        locationId: 'loc-2',
        name: '眼罩',
        identity: 'Me',
      ),
    });
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  Widget buildSubject() {
    final settingsRepo = SettingsRepository();
    final spaceRepo = SpaceRepository();
    final locationRepo = LocationRepository();
    final itemRepo = ItemRepository();
    final itemImageRepo = ItemImageRepository();
    final categoryRepo = CategoryRepository();
    final suiteRepo = SuiteRepository();
    final dailyPlanRepo = DailySuitePlanRepository();
    final reminderRepo = ReminderRepository();

    return MultiRepositoryProvider(
      providers: [RepositoryProvider.value(value: itemImageRepo)],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => SettingsBloc(settingsRepo)..add(LoadSettings()),
          ),
          BlocProvider(
            create: (_) =>
                SpaceBloc(spaceRepo, locationRepo, itemRepo, settingsRepo)
                  ..add(LoadSpaces()),
          ),
          BlocProvider(
            create: (_) =>
                LocationBloc(locationRepo, itemRepo, settingsRepo)
                  ..add(LoadLocations()),
          ),
          BlocProvider(
            create: (_) => ItemBloc(
              itemRepo,
              locationRepo,
              suiteRepo,
              dailyPlanRepo,
              reminderRepo,
              categoryRepo,
            )..add(LoadItems()),
          ),
          BlocProvider(
            create: (_) =>
                CategoryBloc(categoryRepo, itemRepo)..add(LoadCategories()),
          ),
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
          home: SpaceItemsScreen(spaceId: 'space-1'),
        ),
      ),
    );
  }

  testWidgets('switches between category view and location drill-down view', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    // Default mode shows all items in the space
    expect(find.text('羽绒服'), findsOneWidget);
    expect(find.text('眼罩'), findsOneWidget);

    // Switch to location view
    await tester.tap(find.text('按位置'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('space_location_card_loc-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('space_location_card_loc-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('space_add_location_fab')), findsOneWidget);

    // Drill into 床头柜
    await tester.tap(find.byKey(const ValueKey('space_location_card_loc-2')));
    await tester.pumpAndSettle();

    expect(find.text('眼罩'), findsOneWidget);
    expect(find.text('羽绒服'), findsNothing);
    expect(find.byKey(const ValueKey('space_add_item_fab')), findsOneWidget);

    // Return to locations grid
    await tester.tap(
      find.byKey(const ValueKey('space_back_to_locations_chip')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('space_location_card_loc-1')), findsOneWidget);
  });
}
