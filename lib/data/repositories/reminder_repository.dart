import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/hive_constants.dart';
import '../models/reminder.dart';

class ReminderRepository {
  Box<Reminder> get _box => Hive.box<Reminder>(kRemindersBox);

  List<Reminder> getAll() => _box.values.toList();

  List<Reminder> getPending() =>
      _box.values.where((r) => !r.isCompleted).toList();

  Reminder? getById(String id) => _box.get(id);

  Future<void> save(Reminder reminder) => _box.put(reminder.id, reminder);

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> markCompleted(String id) async {
    final reminder = _box.get(id);
    if (reminder != null) {
      reminder.isCompleted = true;
      await _box.put(id, reminder);
    }
  }

  /// Keeps reminder history when its referenced inventory item is removed.
  Future<void> detachItems(Iterable<String> itemIds) async {
    final ids = itemIds.toSet();
    if (ids.isEmpty) return;
    final changed = <String, Reminder>{};
    for (final reminder in _box.values) {
      if (!ids.contains(reminder.itemId)) continue;
      reminder.itemId = null;
      changed[reminder.id] = reminder;
    }
    if (changed.isNotEmpty) await _box.putAll(changed);
  }
}
