import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/hive_constants.dart';
import '../models/space.dart';

class SpaceRepository {
  Box<Space> get _box => Hive.box<Space>(kSpacesBox);

  List<Space> getAll() => _box.values.toList();

  Space? getById(String id) => _box.get(id);

  Future<void> save(Space space) => _box.put(space.id, space);

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  int count() => _box.length;
}
