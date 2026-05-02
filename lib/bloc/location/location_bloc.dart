import 'package:bloc/bloc.dart';
import '../../core/utils/id_generator.dart';
import '../../data/models/location.dart';
import '../../data/repositories/location_repository.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/repositories/settings_repository.dart';
import 'location_event.dart';
import 'location_state.dart';

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final LocationRepository _repo;
  final ItemRepository _itemRepo;
  final SettingsRepository _settingsRepo;

  LocationBloc(this._repo, this._itemRepo, this._settingsRepo) : super(LocationInitial()) {
    on<LoadLocations>(_onLoadLocations);
    on<AddLocation>(_onAddLocation);
    on<UpdateLocation>(_onUpdateLocation);
    on<DeleteLocation>(_onDeleteLocation);
  }

  void _onLoadLocations(LoadLocations event, Emitter<LocationState> emit) {
    emit(LocationLoading());
    try {
      final locations = _repo.getAll();
      emit(LocationsLoaded(locations));
    } catch (e) {
      emit(LocationError(e.toString()));
    }
  }

  Future<void> _onAddLocation(AddLocation event, Emitter<LocationState> emit) async {
    final location = Location(
      id: generateId(),
      spaceId: event.spaceId,
      parentId: event.parentId,
      name: event.name,
      icon: event.icon,
      color: event.color,
      photoPath: event.photoPath,
      sortOrder: _repo.getBySpaceId(event.spaceId).length,
    );
    await _repo.save(location);
    add(LoadLocations());
  }

  Future<void> _onUpdateLocation(UpdateLocation event, Emitter<LocationState> emit) async {
    event.location.updatedAt = DateTime.now();
    await _repo.save(event.location);
    add(LoadLocations());
  }

  Future<void> _onDeleteLocation(DeleteLocation event, Emitter<LocationState> emit) async {
    final settings = _settingsRepo.get();
    final defaultSpaceId = settings?.defaultSpaceId;

    Location? targetLoc;
    if (defaultSpaceId != null) {
      final rootLocs = _repo.getRootLocations(defaultSpaceId);
      if (rootLocs.isNotEmpty) {
        targetLoc = rootLocs.first;
      }
    }

    final locIdsToDelete = <String>[];
    void collectLocs(String id) {
      locIdsToDelete.add(id);
      final children = _repo.getChildren(id);
      for (final child in children) {
        collectLocs(child.id);
      }
    }
    collectLocs(event.id);

    if (targetLoc != null) {
      final allItemIds = <String>[];
      for (final locId in locIdsToDelete) {
        for (final item in _itemRepo.getByLocationId(locId)) {
          allItemIds.add(item.id);
        }
      }
      if (allItemIds.isNotEmpty) {
        await _itemRepo.moveItems(allItemIds, targetLoc.id);
      }
    } else {
      for (final locId in locIdsToDelete) {
        await _itemRepo.deleteByLocationId(locId);
      }
    }

    for (final locId in locIdsToDelete) {
      await _repo.delete(locId);
    }

    add(LoadLocations());
  }
}
