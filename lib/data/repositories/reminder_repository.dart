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
}
