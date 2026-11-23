import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/hive_constants.dart';
import '../../core/utils/id_generator.dart';
import '../models/category.dart';

class CategoryRepository {
  Box<Category> get _box => Hive.box<Category>(kCategoriesBox);

  List<Category> getAll() => _box.values.toList();

  List<Category> getRoots() =>
      _box.values.where((c) => c.parentId == null).toList();

  List<Category> getChildren(String parentId) =>
      _box.values.where((c) => c.parentId == parentId).toList();

  Category? getById(String id) => _box.get(id);

  Future<void> save(Category category) => _box.put(category.id, category);

  Future<Category> create({required String name, String? parentId}) async {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be empty');
    }
    if (parentId != null && getById(parentId) == null) {
      throw ArgumentError.value(parentId, 'parentId', 'must exist');
    }
    final category = Category(
      id: generateId(),
      name: normalizedName,
      parentId: parentId,
      sortOrder: getAll().length,
    );
    await save(category);
    return category;
  }

  Future<List<String>> delete(String id) async {
    final ids = <String>[];
    final visited = <String>{};
    void collect(String categoryId) {
      if (!visited.add(categoryId)) return;
      ids.add(categoryId);
      for (final child in getChildren(categoryId)) {
        collect(child.id);
      }
    }

    collect(id);
    await _box.deleteAll(ids);
    return ids;
  }
}
