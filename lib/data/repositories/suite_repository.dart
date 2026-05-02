import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/hive_constants.dart';
import '../models/suite.dart';

class SuiteRepository {
  Box<Suite> get _box => Hive.box<Suite>(kSuitesBox);

  List<Suite> getAll() => _box.values.toList();

  Suite? getById(String id) => _box.get(id);

  Future<void> save(Suite suite) => _box.put(suite.id, suite);

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  void removeItemFromAllSuites(String itemId) {
    final suites = getAll();
    for (final suite in suites) {
      if (suite.memberItemIds.contains(itemId)) {
        suite.memberItemIds.remove(itemId);
        suite.updatedAt = DateTime.now();
        _box.put(suite.id, suite);
      }
    }
  }
}
