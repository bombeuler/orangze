import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/constants/hive_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/id_generator.dart';
import 'data/models/space.dart';
import 'data/models/location.dart';
import 'data/models/item.dart';
import 'data/models/item_image.dart';
import 'data/models/tag.dart';
import 'data/models/suite.dart';
import 'data/models/reminder.dart';
import 'data/models/app_settings.dart';
import 'data/models/category.dart';
import 'data/models/daily_suite_plan.dart';
import 'data/repositories/space_repository.dart';
import 'data/repositories/location_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/suite_repository.dart';
import 'data/repositories/daily_suite_plan_repository.dart';
import 'data/repositories/item_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeAppData();
  runApp(const OrangzeApp());
}

Future<void> initializeAppData() async {
  await Hive.initFlutter();

  Hive.registerAdapter(SpaceAdapter());
  Hive.registerAdapter(LocationAdapter());
  Hive.registerAdapter(ItemAdapter());
  Hive.registerAdapter(ItemImageAdapter());
  Hive.registerAdapter(TagAdapter());
  Hive.registerAdapter(SuiteAdapter());
  Hive.registerAdapter(ReminderAdapter());
  Hive.registerAdapter(AppSettingsAdapter());
  Hive.registerAdapter(CategoryAdapter());
  Hive.registerAdapter(DailySuitePlanAdapter());

  await Hive.openBox<Space>(kSpacesBox);
  await Hive.openBox<Location>(kLocationsBox);
  await Hive.openBox<Item>(kItemsBox);
  await Hive.openBox<ItemImage>(kItemImagesBox);
  await Hive.openBox<Tag>(kTagsBox);
  await Hive.openBox<Suite>(kSuitesBox);
  await Hive.openBox<Reminder>(kRemindersBox);
  await Hive.openBox<AppSettings>(kSettingsBox);
  await Hive.openBox<Category>(kCategoriesBox);
  await Hive.openBox<DailySuitePlan>(kDailySuitePlansBox);

  await _flattenLocationHierarchy();
  await _ensureDefaultSpace();
  await _migrateItemIdentities();
  await _migrateSuiteIdentities();
  await _migrateDailyBags();
}

/// Retains every legacy location while removing the obsolete parent relation.
Future<void> _flattenLocationHierarchy() async {
  final box = Hive.box<Location>(kLocationsBox);
  final changed = <String, Location>{};
  for (final location in box.values) {
    if (location.parentId == null) continue;
    location.parentId = null;
    location.updatedAt = DateTime.now();
    changed[location.id] = location;
  }
  if (changed.isNotEmpty) await box.putAll(changed);
}

Future<void> _migrateDailyBags() async {
  final plans = DailySuitePlanRepository();
  final suites = SuiteRepository();
  final items = ItemRepository();
  final validItems = {for (final item in items.getAll()) item.id: item};
  for (final plan in plans.getAll()) {
    if (plan.schemaVersion >= 2) continue;
    final itemIds = <String>{
      for (final suiteId in plan.itemIds)
        ...?suites
            .getById(suiteId)
            ?.memberItemIds
            .where((itemId) => validItems[itemId]?.identity == plan.identity),
    };
    await plans.setItemsForDate(plan.identity, plan.date, itemIds);
  }
}

Future<void> _migrateItemIdentities() async {
  final settings = SettingsRepository().get();
  final identity = settings?.activeIdentity ?? settings?.identities.firstOrNull;
  if (identity == null) return;
  final box = Hive.box<Item>(kItemsBox);
  final changed = <String, Item>{};
  for (final item in box.values) {
    if (item.identity?.trim().isNotEmpty == true) continue;
    item.identity = identity;
    item.updatedAt = DateTime.now();
    changed[item.id] = item;
  }
  if (changed.isNotEmpty) await box.putAll(changed);
}

Future<void> _migrateSuiteIdentities() async {
  final settings = SettingsRepository().get();
  final identity = settings?.activeIdentity ?? settings?.identities.firstOrNull;
  if (identity == null) return;
  final suiteRepository = SuiteRepository();
  for (final suite in suiteRepository.getAll()) {
    if (suite.identity.isNotEmpty) continue;
    suite.identity = identity;
    await suiteRepository.save(suite);
  }
}

Future<void> _ensureDefaultSpace() async {
  final settingsRepo = SettingsRepository();
  final spaceRepo = SpaceRepository();
  final locationRepo = LocationRepository();

  final settings = settingsRepo.get();
  if (settings == null) return;

  final existingDefaultId = settings.defaultSpaceId;
  if (existingDefaultId != null) {
    final existing = spaceRepo.getById(existingDefaultId);
    if (existing != null) {
      return;
    }
  }

  final defaultSpace = Space(
    id: generateId(),
    name: '\u9ED8\u8BA4\u7A7A\u95F4', // 默认空间
    icon: Icons.home.codePoint,
    color: AppTheme.seedColor(
      settings.themeColorIndexFor(settings.activeIdentity),
    ).toARGB32(),
  );
  await spaceRepo.save(defaultSpace);

  final uncategorizedLoc = Location(
    id: generateId(),
    spaceId: defaultSpace.id,
    name: '\u672A\u5F52\u7C7B', // 未归类
    sortOrder: 0,
  );
  await locationRepo.save(uncategorizedLoc);

  settings.defaultSpaceId = defaultSpace.id;
  await settingsRepo.save(settings);
}
