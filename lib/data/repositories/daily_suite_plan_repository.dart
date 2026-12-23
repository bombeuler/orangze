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
    Iterable<String> itemIds, {
    Iterable<String>? checkedItemIds,
  }) async {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final ids = itemIds.toSet().toList();
    final idSet = ids.toSet();
    final key = _key(identity, normalizedDate);
    if (ids.isEmpty) {
      await _box.delete(key);
      return;
    }
    final existing = _box.get(key);
    final nextChecked = (checkedItemIds ?? existing?.checkedItemIds ?? const [])
        .where(idSet.contains)
        .toSet()
        .toList();
    if (existing == null) {
      await _box.put(
        key,
        DailySuitePlan(
          id: key,
          identity: identity,
          date: normalizedDate,
          itemIds: ids,
          checkedItemIds: nextChecked,
        ),
      );
      return;
    }
    existing.itemIds = ids;
    existing.checkedItemIds = nextChecked;
    existing.schemaVersion = 2;
    existing.updatedAt = DateTime.now();
    await _box.put(key, existing);
  }

  Future<void> toggleItemChecked(
    String identity,
    DateTime date,
    String itemId,
  ) async {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final key = _key(identity, normalizedDate);
    final existing = _box.get(key);
    if (existing == null || !existing.itemIds.contains(itemId)) return;
    final checked = existing.checkedItemIds.toSet();
    if (!checked.remove(itemId)) {
      checked.add(itemId);
    }
    existing.checkedItemIds = checked
        .where(existing.itemIds.contains)
        .toList();
    existing.updatedAt = DateTime.now();
    await _box.put(key, existing);
  }

  Future<void> resetCheckedItems(String identity, DateTime date) async {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final key = _key(identity, normalizedDate);
    final existing = _box.get(key);
    if (existing == null || existing.checkedItemIds.isEmpty) return;
    existing.checkedItemIds = [];
    existing.updatedAt = DateTime.now();
    await _box.put(key, existing);
  }

  Future<void> copyFromDate(
    String identity,
    DateTime sourceDate,
    DateTime targetDate,
  ) async {
    final source = getByDate(identity, sourceDate);
    if (source == null || source.itemIds.isEmpty) return;
    final target = getByDate(identity, targetDate);
    final merged = {...?target?.itemIds, ...source.itemIds};
    await setItemsForDate(
      identity,
      targetDate,
      merged,
      checkedItemIds: target?.checkedItemIds ?? const [],
    );
  }

  Future<void> removeItemFromAllPlans(String itemId) async {
    await removeItemsFromAllPlans({itemId});
  }

  Future<void> removeItemsFromAllPlans(Iterable<String> itemIds) async {
    final idsToRemove = itemIds.toSet();
    if (idsToRemove.isEmpty) return;
    for (final plan in getAll()) {
      if (!plan.itemIds.any(idsToRemove.contains) &&
          !plan.checkedItemIds.any(idsToRemove.contains)) {
        continue;
      }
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
      final wasChecked = plan.checkedItemIds.contains(itemId);
      await setItemsForDate(
        oldIdentity,
        plan.date,
        plan.itemIds.where((id) => id != itemId),
      );
      final target = getByDate(newIdentity, plan.date);
      await setItemsForDate(
        newIdentity,
        plan.date,
        {...?target?.itemIds, itemId},
        checkedItemIds: {
          ...?target?.checkedItemIds,
          if (wasChecked) itemId,
        },
      );
    }
  }

  Future<void> replaceIdentity(String oldIdentity, String newIdentity) async {
    for (final plan in getAll().where((plan) => plan.identity == oldIdentity)) {
      final target = getByDate(newIdentity, plan.date);
      final merged = {...?target?.itemIds, ...plan.itemIds};
      final mergedChecked = {
        ...?target?.checkedItemIds,
        ...plan.checkedItemIds,
      };
      await setItemsForDate(
        newIdentity,
        plan.date,
        merged,
        checkedItemIds: mergedChecked,
      );
      await _box.delete(plan.id);
    }
  }

  String _key(String identity, DateTime date) =>
      '$identity\u0000${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
