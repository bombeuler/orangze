import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/hive_constants.dart';
import '../models/item_image.dart';

class ItemImageRepository {
  Box<ItemImage> get _box => Hive.box<ItemImage>(kItemImagesBox);

  List<ItemImage> getAll() => _box.values.toList();

  List<ItemImage> getByItemId(String itemId) =>
      (_box.values.where((img) => img.itemId == itemId).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)));

  ItemImage? getById(String id) => _box.get(id);

  Future<void> save(ItemImage image) => _box.put(image.id, image);

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> deleteByItemId(String itemId) async {
    final toDelete = getByItemId(itemId);
    await _box.deleteAll(toDelete.map((e) => e.id));
  }
}
