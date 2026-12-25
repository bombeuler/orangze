import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/reminder/reminder_bloc.dart';
import '../../../bloc/reminder/reminder_event.dart';
import '../../../bloc/reminder/reminder_state.dart';
import '../../../data/models/reminder.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/empty_state.dart';
import '../../common/widgets/responsive_layout.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reminders)),
      body: CenteredContentContainer(
        maxWidth: 800,
        child: BlocBuilder<ReminderBloc, ReminderState>(
        builder: (context, state) {
          if (state is RemindersLoaded) {
            final pending =
                state.reminders.where((r) => !r.isCompleted).toList()..sort(
                  (left, right) => left.remindAt.compareTo(right.remindAt),
                );
            final completed =
                state.reminders.where((r) => r.isCompleted).toList()..sort(
                  (left, right) => right.remindAt.compareTo(left.remindAt),
                );

            if (state.reminders.isEmpty) {
              return EmptyState(
                icon: Icons.notifications_outlined,
                message: l10n.noReminders,
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                if (pending.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      l10n.pending,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  ...pending.map((r) => _ReminderTile(reminder: r)),
                ],
                if (completed.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      l10n.completed,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  ...completed.map((r) => _ReminderTile(reminder: r)),
                ],
              ],
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add),
        label: Text(l10n.addReminder),
      ),
    );
  }

  void _showAddDialog() {
    final titleController = TextEditingController();
    final noteController = TextEditingController();
    DateTime remindAt = DateTime.now().add(const Duration(hours: 1));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(AppLocalizations.of(context).addReminder),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context).reminderTitle,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context).reminderNote,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  title: Text(remindAt.toIso8601String().substring(0, 16)),
                  trailing: const Icon(Icons.edit),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: ctx,
                      initialDate: remindAt,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      if (!ctx.mounted) return;
                      final time = await showTimePicker(
                        context: ctx,
                        initialTime: TimeOfDay.fromDateTime(remindAt),
                      );
                      if (time != null) {
                        if (!ctx.mounted) return;
                        setDialogState(() {
                          remindAt = DateTime(
                            date.year,
                            date.month,
                            date.day,
                            time.hour,
                            time.minute,
                          );
                        });
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppLocalizations.of(context).cancel),
            ),
            FilledButton(
              onPressed: () {
                final title = titleController.text.trim();
                if (title.isEmpty) return;
                context.read<ReminderBloc>().add(
                  AddReminder(
                    title: title,
                    note: noteController.text.isEmpty
                        ? null
                        : noteController.text,
                    remindAt: remindAt,
                  ),
                );
                Navigator.pop(ctx);
              },
              child: Text(AppLocalizations.of(context).save),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  final Reminder reminder;

  const _ReminderTile({required this.reminder});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          reminder.isCompleted
              ? Icons.check_circle
              : Icons.notifications_active,
          color: reminder.isCompleted
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.tertiary,
        ),
        title: Text(
          reminder.title,
          style: TextStyle(
            decoration: reminder.isCompleted
                ? TextDecoration.lineThrough
                : null,
          ),
        ),
        subtitle: Text(
          reminder.isCompleted || !isReminderOverdue(reminder)
              ? _displayDate(context, reminder.remindAt)
              : '${AppLocalizations.of(context).expired} · ${_displayDate(context, reminder.remindAt)}',
          style: TextStyle(
            color: reminder.isCompleted || !isReminderOverdue(reminder)
                ? null
                : Theme.of(context).colorScheme.error,
          ),
        ),
        trailing: reminder.isCompleted
            ? IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  context.read<ReminderBloc>().add(DeleteReminder(reminder.id));
                },
              )
            : IconButton(
                icon: const Icon(Icons.check, color: Colors.green),
                onPressed: () {
                  context.read<ReminderBloc>().add(
                    MarkReminderCompleted(reminder.id),
                  );
                },
              ),
      ),
    );
  }
}

bool isReminderOverdue(Reminder reminder, [DateTime? now]) =>
    !reminder.isCompleted && reminder.remindAt.isBefore(now ?? DateTime.now());

String _displayDate(BuildContext context, DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(date.year, date.month, date.day);
  final time = TimeOfDay.fromDateTime(date).format(context);
  if (target == today) {
    return '${AppLocalizations.of(context).reminders} · $time';
  }
  if (target == today.add(const Duration(days: 1))) {
    return '${AppLocalizations.of(context).tomorrow} · $time';
  }
  return '${date.year}/${date.month}/${date.day} · $time';
}
