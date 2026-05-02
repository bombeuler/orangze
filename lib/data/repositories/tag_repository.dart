import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/hive_constants.dart';
import '../models/tag.dart';

class TagRepository {
  Box<Tag> get _box => Hive.box<Tag>(kTagsBox);

  List<Tag> getAll() => _box.values.toList();

  Tag? getById(String id) => _box.get(id);

  Future<void> save(Tag tag) => _box.put(tag.id, tag);

  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
