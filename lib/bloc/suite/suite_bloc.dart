import 'package:bloc/bloc.dart';
import '../../core/utils/id_generator.dart';
import '../../data/models/suite.dart';
import '../../data/repositories/suite_repository.dart';
import '../../data/repositories/item_repository.dart';
import 'suite_event.dart';
import 'suite_state.dart';

class SuiteBloc extends Bloc<SuiteEvent, SuiteState> {
  final SuiteRepository _repo;
  final ItemRepository _itemRepo;

  SuiteBloc(this._repo, this._itemRepo) : super(SuiteInitial()) {
    on<LoadSuites>(_onLoadSuites);
    on<AddSuite>(_onAddSuite);
    on<UpdateSuite>(_onUpdateSuite);
    on<DeleteSuite>(_onDeleteSuite);
    on<MoveSuiteMembers>(_onMoveSuiteMembers);
  }

  void _onLoadSuites(LoadSuites event, Emitter<SuiteState> emit) {
    emit(SuiteLoading());
    try {
      final suites = _repo.getAll();
      emit(SuitesLoaded(suites));
    } catch (e) {
      emit(SuiteError(e.toString()));
    }
  }

  Future<void> _onAddSuite(AddSuite event, Emitter<SuiteState> emit) async {
    final suite = Suite(
      id: generateId(),
      name: event.name,
      memberItemIds: event.memberItemIds,
      coverItemId: event.coverItemId,
    );
    await _repo.save(suite);
    add(LoadSuites());
  }

  Future<void> _onUpdateSuite(UpdateSuite event, Emitter<SuiteState> emit) async {
    event.suite.updatedAt = DateTime.now();
    await _repo.save(event.suite);
    add(LoadSuites());
  }

  Future<void> _onDeleteSuite(DeleteSuite event, Emitter<SuiteState> emit) async {
    await _repo.delete(event.id);
    add(LoadSuites());
  }

  Future<void> _onMoveSuiteMembers(
    MoveSuiteMembers event,
    Emitter<SuiteState> emit,
  ) async {
    final suite = _repo.getById(event.suiteId);
    if (suite == null) return;

    await _itemRepo.moveItems(suite.memberItemIds, event.newLocationId);
  }
}
