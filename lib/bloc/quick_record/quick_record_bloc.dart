import 'package:bloc/bloc.dart';
import 'quick_record_event.dart';
import 'quick_record_state.dart';

class QuickRecordBloc extends Bloc<QuickRecordEvent, QuickRecordState> {
  QuickRecordBloc(super.initialState) {
    on<SetLastUsedLocation>(_onSetLastUsed);
    on<ClearLastUsed>(_onClear);
  }

  void _onSetLastUsed(
    SetLastUsedLocation event,
    Emitter<QuickRecordState> emit,
  ) {
    emit(state.copyWith(lastUsedLocationId: event.locationId));
  }

  void _onClear(
    ClearLastUsed event,
    Emitter<QuickRecordState> emit,
  ) {
    emit(QuickRecordState.initial());
  }
}
