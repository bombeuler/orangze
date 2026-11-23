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
}
