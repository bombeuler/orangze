import 'package:flutter_test/flutter_test.dart';
import 'package:orangze/data/models/reminder.dart';
import 'package:orangze/ui/profile/screens/reminders_screen.dart';

void main() {
  test('marks only incomplete reminders in the past as overdue', () {
    final now = DateTime(2026, 11, 23, 12);
    final overdue = Reminder(
      id: 'overdue',
      title: 'Overdue',
      remindAt: now.subtract(const Duration(minutes: 1)),
    );
    final completed = Reminder(
      id: 'completed',
      title: 'Completed',
      remindAt: now.subtract(const Duration(minutes: 1)),
      isCompleted: true,
    );
    final upcoming = Reminder(
      id: 'upcoming',
      title: 'Upcoming',
      remindAt: now.add(const Duration(minutes: 1)),
    );

    expect(isReminderOverdue(overdue, now), isTrue);
    expect(isReminderOverdue(completed, now), isFalse);
    expect(isReminderOverdue(upcoming, now), isFalse);
  });
}
