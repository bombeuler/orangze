import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/hive_constants.dart';
import '../models/daily_suite_plan.dart';

class DailySuitePlanRepository {
  Box<DailySuitePlan> get _box => Hive.box<DailySuitePlan>(kDailySuitePlansBox);

  List<DailySuitePlan> getAll() => _box.values.toList();

  DailySuitePlan? getByDate(String identity, DateTime date) =>
      _box.get(_key(identity, date));

  Future<void> setItemsForDate(
    String identity,
    DateTime date,
    Iterable<String> itemIds,
  ) async {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final ids = itemIds.toSet().toList();
    final key = _key(identity, normalizedDate);
    if (ids.isEmpty) {
      await _box.delete(key);
      return;
    }
    final existing = _box.get(key);
    if (existing == null) {
      await _box.put(
        key,
        DailySuitePlan(
          id: key,
          identity: identity,
          date: normalizedDate,
          itemIds: ids,
        ),
      );
      return;
    }
    existing.itemIds = ids;
    existing.schemaVersion = 2;
    existing.updatedAt = DateTime.now();
    await _box.put(key, existing);
  }

  Future<void> removeItemFromAllPlans(String itemId) async {
    await removeItemsFromAllPlans({itemId});
  }

  Future<void> removeItemsFromAllPlans(Iterable<String> itemIds) async {
    final idsToRemove = itemIds.toSet();
    if (idsToRemove.isEmpty) return;
    for (final plan in getAll()) {
      if (!plan.itemIds.any(idsToRemove.contains)) continue;
      final ids = plan.itemIds
          .where((id) => !idsToRemove.contains(id))
          .toList();
      await setItemsForDate(plan.identity, plan.date, ids);
    }
  }

  Future<void> moveItemToIdentity(
    String itemId,
    String oldIdentity,
    String newIdentity,
  ) async {
    if (oldIdentity == newIdentity) return;
    for (final plan in getAll().where(
      (plan) => plan.identity == oldIdentity && plan.itemIds.contains(itemId),
    )) {
      await setItemsForDate(
        oldIdentity,
        plan.date,
        plan.itemIds.where((id) => id != itemId),
      );
      final target = getByDate(newIdentity, plan.date);
      await setItemsForDate(newIdentity, plan.date, {
        ...?target?.itemIds,
        itemId,
      });
    }
  }

  Future<void> replaceIdentity(String oldIdentity, String newIdentity) async {
    for (final plan in getAll().where((plan) => plan.identity == oldIdentity)) {
      final target = getByDate(newIdentity, plan.date);
      final merged = {...?target?.itemIds, ...plan.itemIds};
      await setItemsForDate(newIdentity, plan.date, merged);
      await _box.delete(plan.id);
    }
  }

  String _key(String identity, DateTime date) =>
      '$identity\u0000${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
