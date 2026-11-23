import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/hive_constants.dart';
import '../../core/utils/id_generator.dart';
import '../models/tag.dart';

class TagRepository {
  Box<Tag> get _box => Hive.box<Tag>(kTagsBox);

  List<Tag> getAll() => _box.values.toList();

  Tag? getById(String id) => _box.get(id);

  Future<void> save(Tag tag) => _box.put(tag.id, tag);

  Future<Tag> create({
    required String name,
    required int color,
    int? icon,
  }) async {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be empty');
    }
    final tag = Tag(
      id: generateId(),
      name: normalizedName,
      color: color,
      icon: icon,
    );
    await save(tag);
    return tag;
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
