import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/constants/hive_constants.dart';
import 'data/models/app_settings.dart';
import 'data/models/item.dart';
import 'data/models/location.dart';
import 'data/models/space.dart';
import 'data/models/suite.dart';
import 'data/models/tag.dart';
import 'data/repositories/daily_suite_plan_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'main.dart' show initializeAppData;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeAppData();
  await _seedDemoData();
  runApp(const OrangzeApp());
}

Future<void> _seedDemoData() async {
  final settingsRepository = SettingsRepository();
  var settings = settingsRepository.get();
  if (settings == null) {
    settings = AppSettings();
    await Hive.box<AppSettings>(kSettingsBox).put('singleton', settings);
  }
  final identity = settings.activeIdentity ?? settings.identities.first;
  const spaceId = 'demo_space';
  const cabinetId = 'demo_location_cabinet';
  const drawerId = 'demo_location_drawer';
  const tagId = 'demo_tag';
  const chargerId = 'demo_item_charger';
  const bottleId = 'demo_item_bottle';
  const umbrellaId = 'demo_item_umbrella';

  await Hive.box<Space>(kSpacesBox).put(
    spaceId,
    Space(id: spaceId, name: '演示收纳空间', icon: 0xe88a, color: 0xff4f46e5),
  );
  await Hive.box<Location>(kLocationsBox).putAll({
    cabinetId: Location(
      id: cabinetId,
      spaceId: spaceId,
      name: '玄关柜',
      sortOrder: 0,
    ),
    drawerId: Location(
      id: drawerId,
      spaceId: spaceId,
      name: '上层抽屉',
      sortOrder: 1,
    ),
  });
  await Hive.box<Tag>(
    kTagsBox,
  ).put(tagId, Tag(id: tagId, name: '出行', color: 0xff0ea5e9));
  await Hive.box<Item>(kItemsBox).putAll({
    chargerId: Item(
      id: chargerId,
      locationId: drawerId,
      name: '65W 充电器',
      quantity: 1,
      note: '笔记本和手机共用',
      tags: [tagId],
      isFrequent: true,
      identity: identity,
    ),
    bottleId: Item(
      id: bottleId,
      locationId: cabinetId,
      name: '保温水杯',
      quantity: 1,
      tags: [tagId],
      identity: identity,
    ),
    umbrellaId: Item(
      id: umbrellaId,
      locationId: cabinetId,
      name: '折叠雨伞',
      quantity: 1,
      note: '下雨天随身带',
      identity: identity,
    ),
  });
  await Hive.box<Suite>(kSuitesBox).put(
    'demo_suite_weekend',
    Suite(
      id: 'demo_suite_weekend',
      name: '周末出门',
      identity: identity,
      memberItemIds: [chargerId, bottleId],
      coverItemId: chargerId,
    ),
  );
  final plans = DailySuitePlanRepository();
  await plans.setItemsForDate(identity, DateTime.now(), [chargerId, bottleId]);
  await plans.setItemsForDate(
    identity,
    DateTime.now().add(const Duration(days: 1)),
    [umbrellaId],
  );
}
