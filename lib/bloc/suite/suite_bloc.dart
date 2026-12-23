import 'package:bloc/bloc.dart';
import '../../core/utils/id_generator.dart';
import '../../data/models/suite.dart';
import '../../data/repositories/suite_repository.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/repositories/daily_suite_plan_repository.dart';
import '../../data/repositories/settings_repository.dart';
import 'suite_event.dart';
import 'suite_state.dart';

class SuiteBloc extends Bloc<SuiteEvent, SuiteState> {
  final SuiteRepository _repo;
  final ItemRepository _itemRepo;
  final DailySuitePlanRepository _dailyPlanRepo;
  final SettingsRepository _settingsRepo;

  SuiteBloc(this._repo, this._itemRepo, this._dailyPlanRepo, this._settingsRepo)
    : super(SuiteInitial()) {
    on<LoadSuites>(_onLoadSuites);
    on<AddSuite>(_onAddSuite);
    on<UpdateSuite>(_onUpdateSuite);
    on<DeleteSuite>(_onDeleteSuite);
    on<MoveSuiteMembers>(_onMoveSuiteMembers);
    on<SetDailyBagItems>(_onSetDailyBagItems);
    on<ToggleDailyBagItemChecked>(_onToggleDailyBagItemChecked);
    on<ResetDailyBagChecks>(_onResetDailyBagChecks);
    on<CopyDailyBagFromDate>(_onCopyDailyBagFromDate);
  }

  void _onLoadSuites(LoadSuites event, Emitter<SuiteState> emit) {
    emit(SuiteLoading());
    try {
      final identity = _settingsRepo.get()?.activeIdentity;
      final suites = identity == null
          ? <Suite>[]
          : _repo.getByIdentity(identity);
      emit(SuitesLoaded(suites));
    } catch (e) {
      emit(SuiteError(e.toString()));
    }
  }

  Future<void> _onAddSuite(AddSuite event, Emitter<SuiteState> emit) async {
    try {
      _validateSuiteMembers(
        event.identity,
        event.memberItemIds,
        event.coverItemId,
      );
      final suite = Suite(
        id: generateId(),
        name: event.name,
        memberItemIds: event.memberItemIds,
        coverItemId: event.coverItemId,
        identity: event.identity,
      );
      await _repo.save(suite);
      emit(SuiteSaved());
      add(LoadSuites());
    } catch (e) {
      emit(SuiteError(e.toString()));
    }
  }

  Future<void> _onUpdateSuite(
    UpdateSuite event,
    Emitter<SuiteState> emit,
  ) async {
    try {
      final suite = _repo.getById(event.id);
      if (suite == null) throw StateError('Suite no longer exists');
      _validateSuiteMembers(
        suite.identity,
        event.memberItemIds,
        event.coverItemId,
      );
      suite.name = event.name;
      suite.memberItemIds = event.memberItemIds.toSet().toList();
      suite.coverItemId = event.coverItemId;
      suite.updatedAt = DateTime.now();
      await _repo.save(suite);
      emit(SuiteSaved());
      add(LoadSuites());
    } catch (e) {
      emit(SuiteError(e.toString()));
    }
  }

  Future<void> _onDeleteSuite(
    DeleteSuite event,
    Emitter<SuiteState> emit,
  ) async {
    try {
      await _repo.delete(event.id);
      add(LoadSuites());
    } catch (error) {
      emit(SuiteError(error.toString()));
    }
  }

  Future<void> _onSetDailyBagItems(
    SetDailyBagItems event,
    Emitter<SuiteState> emit,
  ) async {
    try {
      final allowedIds = _itemRepo
          .getAll()
          .where((item) => item.identity == event.identity)
          .map((item) => item.id)
          .toSet();
      if (event.itemIds.any((id) => !allowedIds.contains(id))) {
        throw ArgumentError(
          'A daily bag item must belong to the active identity',
        );
      }
      await _dailyPlanRepo.setItemsForDate(
        event.identity,
        event.date,
        event.itemIds,
      );
      emit(SuiteSaved());
      add(LoadSuites());
    } catch (error) {
      emit(SuiteError(error.toString()));
    }
  }

  Future<void> _onToggleDailyBagItemChecked(
    ToggleDailyBagItemChecked event,
    Emitter<SuiteState> emit,
  ) async {
    try {
      await _dailyPlanRepo.toggleItemChecked(
        event.identity,
        event.date,
        event.itemId,
      );
      add(LoadSuites());
    } catch (error) {
      emit(SuiteError(error.toString()));
    }
  }

  Future<void> _onResetDailyBagChecks(
    ResetDailyBagChecks event,
    Emitter<SuiteState> emit,
  ) async {
    try {
      await _dailyPlanRepo.resetCheckedItems(event.identity, event.date);
      add(LoadSuites());
    } catch (error) {
      emit(SuiteError(error.toString()));
    }
  }

  Future<void> _onCopyDailyBagFromDate(
    CopyDailyBagFromDate event,
    Emitter<SuiteState> emit,
  ) async {
    try {
      await _dailyPlanRepo.copyFromDate(
        event.identity,
        event.sourceDate,
        event.targetDate,
      );
      add(LoadSuites());
    } catch (error) {
      emit(SuiteError(error.toString()));
    }
  }

  Future<void> _onMoveSuiteMembers(
    MoveSuiteMembers event,
    Emitter<SuiteState> emit,
  ) async {
    try {
      final suite = _repo.getById(event.suiteId);
      if (suite == null) {
        emit(SuiteError('Suite no longer exists'));
        add(LoadSuites());
        return;
      }

      await _itemRepo.moveItems(suite.memberItemIds, event.newLocationId);
      emit(SuiteMembersMoved());
      add(LoadSuites());
    } catch (error) {
      emit(SuiteError(error.toString()));
      add(LoadSuites());
    }
  }

  void _validateSuiteMembers(
    String identity,
    Iterable<String> memberItemIds,
    String? coverItemId,
  ) {
    final memberIds = memberItemIds.toSet();
    final allowedIds = _itemRepo
        .getAll()
        .where((item) => item.identity == identity)
        .map((item) => item.id)
        .toSet();
    if (memberIds.any((id) => !allowedIds.contains(id))) {
      throw ArgumentError('A suite member must belong to the suite identity');
    }
    if (coverItemId != null && !memberIds.contains(coverItemId)) {
      throw ArgumentError('A suite cover must be a suite member');
    }
  }
}
