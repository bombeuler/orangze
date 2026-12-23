import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:orangze/core/constants/hive_constants.dart';
import 'package:orangze/data/models/daily_suite_plan.dart';
import 'package:orangze/data/repositories/daily_suite_plan_repository.dart';

void main() {
  late Directory tempDirectory;
  late DailySuitePlanRepository repository;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'orangze_daily_plan_test_',
    );
    Hive.init(tempDirectory.path);
    Hive.registerAdapter(DailySuitePlanAdapter());
    await Hive.openBox<DailySuitePlan>(kDailySuitePlansBox);
    repository = DailySuitePlanRepository();
  });

  setUp(() => Hive.box<DailySuitePlan>(kDailySuitePlansBox).clear());

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test('normalizes dates and stores multiple deduplicated items', () async {
    await repository.setItemsForDate('Me', DateTime(2026, 7, 13, 22, 15), [
      'laptop',
      'bottle',
      'laptop',
    ]);

    final plan = repository.getByDate('Me', DateTime(2026, 7, 13));

    expect(plan!.date, DateTime(2026, 7, 13));
    expect(plan.itemIds, ['laptop', 'bottle']);
  });

  test('keeps plans separate by identity and removes empty plans', () async {
    final date = DateTime(2026, 7, 13);
    await repository.setItemsForDate('Me', date, ['laptop']);
    await repository.setItemsForDate('Family', date, ['bottle']);
    await repository.setItemsForDate('Me', date, []);

    expect(repository.getByDate('Me', date), isNull);
    expect(repository.getByDate('Family', date)!.itemIds, ['bottle']);
  });

  test('removing an item updates every matching bag', () async {
    await repository.setItemsForDate('Me', DateTime(2026, 7, 13), [
      'laptop',
      'bottle',
    ]);
    await repository.setItemsForDate('Me', DateTime(2026, 7, 14), ['bottle']);

    await repository.removeItemFromAllPlans('bottle');

    expect(repository.getByDate('Me', DateTime(2026, 7, 13))!.itemIds, [
      'laptop',
    ]);
    expect(repository.getByDate('Me', DateTime(2026, 7, 14)), isNull);
  });

  test('toggles, resets, and cleans checkedItemIds consistently', () async {
    final day = DateTime(2026, 7, 13);
    await repository.setItemsForDate('Me', day, ['laptop', 'bottle']);

    await repository.toggleItemChecked('Me', day, 'laptop');
    expect(repository.getByDate('Me', day)!.checkedItemIds, ['laptop']);

    // Adding another item preserves existing checked items
    await repository.setItemsForDate('Me', day, [
      'laptop',
      'bottle',
      'umbrella',
    ]);
    expect(repository.getByDate('Me', day)!.checkedItemIds, ['laptop']);

    // Removing a checked item drops it from checkedItemIds too
    await repository.removeItemFromAllPlans('laptop');
    expect(repository.getByDate('Me', day)!.checkedItemIds, isEmpty);

    await repository.toggleItemChecked('Me', day, 'bottle');
    await repository.resetCheckedItems('Me', day);
    expect(repository.getByDate('Me', day)!.checkedItemIds, isEmpty);
  });

  test('copyFromDate copies yesterday items without copying checks', () async {
    final yesterday = DateTime(2026, 7, 12);
    final today = DateTime(2026, 7, 13);
    await repository.setItemsForDate('Me', yesterday, ['laptop', 'bottle']);
    await repository.toggleItemChecked('Me', yesterday, 'laptop');

    await repository.copyFromDate('Me', yesterday, today);

    final copied = repository.getByDate('Me', today)!;
    expect(copied.itemIds, ['laptop', 'bottle']);
    expect(copied.checkedItemIds, isEmpty);
  });
}
