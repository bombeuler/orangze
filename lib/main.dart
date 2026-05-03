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
import 'data/repositories/space_repository.dart';
import 'data/repositories/location_repository.dart';
import 'data/repositories/settings_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(SpaceAdapter());
  Hive.registerAdapter(LocationAdapter());
  Hive.registerAdapter(ItemAdapter());
  Hive.registerAdapter(ItemImageAdapter());
  Hive.registerAdapter(TagAdapter());
  Hive.registerAdapter(SuiteAdapter());
  Hive.registerAdapter(ReminderAdapter());
  Hive.registerAdapter(AppSettingsAdapter());

  await Hive.openBox<Space>(kSpacesBox);
  await Hive.openBox<Location>(kLocationsBox);
  await Hive.openBox<Item>(kItemsBox);
  await Hive.openBox<ItemImage>(kItemImagesBox);
  await Hive.openBox<Tag>(kTagsBox);
  await Hive.openBox<Suite>(kSuitesBox);
  await Hive.openBox<Reminder>(kRemindersBox);
  await Hive.openBox<AppSettings>(kSettingsBox);

  await _ensureDefaultSpace();

  runApp(const OrangzeApp());
}

Future<void> _ensureDefaultSpace() async {
  final settingsRepo = SettingsRepository();
  final spaceRepo = SpaceRepository();
  final locationRepo = LocationRepository();

  final settings = settingsRepo.get();
  if (settings == null) return;

  final existingDefaultId = settings.defaultSpaceId;
  final spaceColor = AppTheme.seedColor(settings.themeColorIndex).value;

  if (existingDefaultId != null) {
    final existing = spaceRepo.getById(existingDefaultId);
    if (existing != null) {
      existing.icon = Icons.home.codePoint;
      existing.color = spaceColor;
      await spaceRepo.save(existing);
      return;
    }
  }

  final defaultSpace = Space(
    id: generateId(),
    name: '\u9ED8\u8BA4\u7A7A\u95F4', // 默认空间
    icon: Icons.home.codePoint,
    color: spaceColor,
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
