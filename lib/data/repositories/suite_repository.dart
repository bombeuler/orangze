import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/hive_constants.dart';
import '../models/suite.dart';

class SuiteRepository {
  Box<Suite> get _box => Hive.box<Suite>(kSuitesBox);

  List<Suite> getAll() => _box.values.toList();

  List<Suite> getByIdentity(String identity) =>
      _box.values.where((suite) => suite.identity == identity).toList();

  Suite? getById(String id) => _box.get(id);

  Future<void> save(Suite suite) => _box.put(suite.id, suite);

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> replaceIdentity(String oldIdentity, String newIdentity) async {
    for (final suite in _box.values) {
      if (suite.identity != oldIdentity) continue;
      suite.identity = newIdentity;
      suite.updatedAt = DateTime.now();
      await _box.put(suite.id, suite);
    }
  }

  Future<void> removeItemFromAllSuites(String itemId) async {
    await removeItemsFromAllSuites({itemId});
  }

  Future<void> removeItemsFromAllSuites(Iterable<String> itemIds) async {
    final ids = itemIds.toSet();
    if (ids.isEmpty) return;
    final changed = <String, Suite>{};
    final suites = getAll();
    for (final suite in suites) {
      final isMember = suite.memberItemIds.any(ids.contains);
      final isCover = ids.contains(suite.coverItemId);
      if (isMember || isCover) {
        suite.memberItemIds = suite.memberItemIds
            .where((itemId) => !ids.contains(itemId))
            .toList();
        if (isCover) suite.coverItemId = null;
        suite.updatedAt = DateTime.now();
        changed[suite.id] = suite;
      }
    }
    if (changed.isNotEmpty) await _box.putAll(changed);
  }
}
