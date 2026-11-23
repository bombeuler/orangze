import 'package:bloc/bloc.dart';
import '../../core/utils/id_generator.dart';
import '../../data/models/reminder.dart';
import '../../data/repositories/reminder_repository.dart';
import 'reminder_event.dart';
import 'reminder_state.dart';

class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  final ReminderRepository _repo;

  ReminderBloc(this._repo) : super(ReminderInitial()) {
    on<LoadReminders>(_onLoadReminders);
    on<AddReminder>(_onAddReminder);
    on<MarkReminderCompleted>(_onMarkCompleted);
    on<DeleteReminder>(_onDeleteReminder);
  }

  void _onLoadReminders(LoadReminders event, Emitter<ReminderState> emit) {
    emit(ReminderLoading());
    try {
      final reminders = _repo.getAll();
      emit(RemindersLoaded(reminders));
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<void> _onAddReminder(
    AddReminder event,
    Emitter<ReminderState> emit,
  ) async {
    final reminder = Reminder(
      id: generateId(),
      itemId: event.itemId,
      title: event.title,
      note: event.note,
      remindAt: event.remindAt,
      isCustom: event.isCustom,
    );
    await _repo.save(reminder);
    add(LoadReminders());
  }

  Future<void> _onMarkCompleted(
    MarkReminderCompleted event,
    Emitter<ReminderState> emit,
  ) async {
    await _repo.markCompleted(event.id);
    add(LoadReminders());
  }

  Future<void> _onDeleteReminder(
    DeleteReminder event,
    Emitter<ReminderState> emit,
  ) async {
    await _repo.delete(event.id);
    add(LoadReminders());
  }
}
