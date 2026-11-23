import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/hive_constants.dart';
import '../models/item.dart';

class ItemRepository {
  Box<Item> get _box => Hive.box<Item>(kItemsBox);

  List<Item> getAll() => _box.values.toList();

  List<Item> getByLocationId(String locationId) =>
      _box.values.where((i) => i.locationId == locationId).toList();

  Item? getById(String id) => _box.get(id);

  List<Item> getByIds(List<String> ids) =>
      ids.map((id) => _box.get(id)).whereType<Item>().toList();

  Future<void> save(Item item) => _box.put(item.id, item);

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> moveItem(String itemId, String newLocationId) async {
    final item = _box.get(itemId);
    if (item != null) {
      item.locationId = newLocationId;
      item.updatedAt = DateTime.now();
      await _box.put(itemId, item);
    }
  }

  Future<void> moveItems(List<String> itemIds, String newLocationId) async {
    final now = DateTime.now();
    final changed = <String, Item>{};
    for (final id in itemIds.toSet()) {
      final item = _box.get(id);
      if (item == null || item.locationId == newLocationId) continue;
      item.locationId = newLocationId;
      item.updatedAt = now;
      changed[id] = item;
    }
    if (changed.isNotEmpty) await _box.putAll(changed);
  }

  Future<void> setCategoryForItems(
    Iterable<String> itemIds,
    String? categoryId,
  ) async {
    final now = DateTime.now();
    final changed = <String, Item>{};
    for (final id in itemIds.toSet()) {
      final item = _box.get(id);
      if (item == null || item.categoryId == categoryId) continue;
      item.categoryId = categoryId;
      item.updatedAt = now;
      changed[id] = item;
    }
    if (changed.isNotEmpty) await _box.putAll(changed);
  }

  Future<void> deleteAll(Iterable<String> itemIds) async {
    final ids = itemIds.toSet();
    if (ids.isNotEmpty) await _box.deleteAll(ids);
  }

  Future<void> deleteByLocationId(String locationId) async {
    final toDelete = getByLocationId(locationId);
    await _box.deleteAll(toDelete.map((e) => e.id));
  }

  Future<void> clearCategoryIds(Iterable<String> categoryIds) async {
    final ids = categoryIds.toSet();
    for (final item in _box.values) {
      if (item.categoryId != null && ids.contains(item.categoryId)) {
        item.categoryId = null;
        item.updatedAt = DateTime.now();
        await _box.put(item.id, item);
      }
    }
  }

  Future<void> removeTagId(String tagId) async {
    for (final item in _box.values) {
      if (!item.tags.contains(tagId)) continue;
      item.tags = item.tags.where((id) => id != tagId).toList();
      item.updatedAt = DateTime.now();
      await _box.put(item.id, item);
    }
  }

  Future<List<String>> replaceIdentity(
    String oldIdentity,
    String newIdentity,
  ) async {
    final updatedIds = <String>[];
    for (final item in _box.values) {
      if (item.identity != oldIdentity) continue;
      item.identity = newIdentity;
      item.updatedAt = DateTime.now();
      await _box.put(item.id, item);
      updatedIds.add(item.id);
    }
    return updatedIds;
  }

  Future<void> setIdentityForItems(
    Iterable<String> itemIds,
    String? identity,
  ) async {
    for (final id in itemIds) {
      final item = _box.get(id);
      if (item == null) continue;
      item.identity = identity;
      item.updatedAt = DateTime.now();
      await _box.put(id, item);
    }
  }

  int countByIdentity(String identity) =>
      _box.values.where((item) => item.identity == identity).length;

  int countByLocationId(String locationId) =>
      _box.values.where((i) => i.locationId == locationId).length;

  List<Item> search(String query) {
    final lower = query.toLowerCase();
    return _box.values.where((i) {
      return i.name.toLowerCase().contains(lower) ||
          (i.note?.toLowerCase().contains(lower) ?? false);
    }).toList();
  }
}
