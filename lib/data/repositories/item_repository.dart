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
    for (final id in itemIds) {
      await moveItem(id, newLocationId);
    }
  }

  Future<void> deleteByLocationId(String locationId) async {
    final toDelete = getByLocationId(locationId);
    await _box.deleteAll(toDelete.map((e) => e.id));
  }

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
