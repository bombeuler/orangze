abstract class ReminderEvent {}

class LoadReminders extends ReminderEvent {}

class AddReminder extends ReminderEvent {
  final String title;
  final String? note;
  final DateTime remindAt;
  final String? itemId;
  final bool isCustom;

  AddReminder({
    required this.title,
    this.note,
    required this.remindAt,
    this.itemId,
    this.isCustom = true,
  });
}

class MarkReminderCompleted extends ReminderEvent {
  final String id;

  MarkReminderCompleted(this.id);
}

class DeleteReminder extends ReminderEvent {
  final String id;

  DeleteReminder(this.id);
}
