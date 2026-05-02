import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/hive_constants.dart';
import '../models/location.dart';
import '../models/item.dart';

class LocationRepository {
  Box<Location> get _box => Hive.box<Location>(kLocationsBox);

  List<Location> getAll() => _box.values.toList();

  List<Location> getBySpaceId(String spaceId) =>
      _box.values.where((l) => l.spaceId == spaceId).toList();

  List<Location> getByParentId(String parentId) =>
      _box.values.where((l) => l.parentId == parentId).toList();

  List<Location> getRootLocations(String spaceId) =>
      _box.values.where((l) => l.spaceId == spaceId && l.parentId == null).toList();

  List<Location> getChildren(String parentId) =>
      _box.values.where((l) => l.parentId == parentId).toList();

  Location? getById(String id) => _box.get(id);

  Future<void> save(Location location) => _box.put(location.id, location);

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> deleteBySpaceId(String spaceId) async {
    final toDelete = getBySpaceId(spaceId);
    await _box.deleteAll(toDelete.map((e) => e.id));
  }

  int itemCount(String locationId) {
    return Hive.box<Item>(kItemsBox).values
        .where((i) => i.locationId == locationId)
        .length;
  }

  int totalItemCountRecursive(String locationId) {
    int count = itemCount(locationId);
    for (final child in getChildren(locationId)) {
      count += totalItemCountRecursive(child.id);
    }
    return count;
  }
}
