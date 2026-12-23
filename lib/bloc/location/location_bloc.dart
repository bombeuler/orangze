import 'package:bloc/bloc.dart';
import '../../core/utils/id_generator.dart';
import '../../data/models/location.dart';
import '../../data/repositories/location_repository.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/services/image_service.dart';
import 'location_event.dart';
import 'location_state.dart';

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final LocationRepository _repo;
  final ItemRepository _itemRepo;
  final SettingsRepository _settingsRepo;
  final ImageService _imageService;

  LocationBloc(
    this._repo,
    this._itemRepo,
    this._settingsRepo, [
    ImageService? imageService,
  ]) : _imageService = imageService ?? ImageService(),
       super(LocationInitial()) {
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

  Future<void> _onAddLocation(
    AddLocation event,
    Emitter<LocationState> emit,
  ) async {
    try {
      final location = Location(
        id: generateId(),
        spaceId: event.spaceId,
        name: event.name,
        icon: event.icon,
        color: event.color,
        photoPath: event.photoPath,
        sortOrder: _repo.getBySpaceId(event.spaceId).length,
      );
      await _repo.save(location);
      emit(LocationSaved());
      add(LoadLocations());
    } catch (e) {
      emit(LocationError(e.toString()));
    }
  }

  Future<void> _onUpdateLocation(
    UpdateLocation event,
    Emitter<LocationState> emit,
  ) async {
    try {
      final existing = _repo.getById(event.id);
      if (existing == null) throw StateError('Location no longer exists');
      final location = Location(
        id: existing.id,
        spaceId: existing.spaceId,
        parentId: null,
        name: event.name,
        icon: event.icon,
        color: event.color,
        photoPath: event.photoPath,
        sortOrder: existing.sortOrder,
        createdAt: existing.createdAt,
        updatedAt: DateTime.now(),
      );
      await _repo.save(location);
      emit(LocationSaved());
      add(LoadLocations());
    } catch (e) {
      emit(LocationError(e.toString()));
    }
  }

  Future<void> _onDeleteLocation(
    DeleteLocation event,
    Emitter<LocationState> emit,
  ) async {
    final location = _repo.getById(event.id);
    if (location == null) return;

    final settings = _settingsRepo.get();
    final defaultSpaceId = settings?.defaultSpaceId;

    Location? targetLoc;
    if (defaultSpaceId != null) {
      targetLoc = _repo
          .getBySpaceId(defaultSpaceId)
          .where((candidate) => candidate.id != location.id)
          .firstOrNull;
    }

    if (targetLoc == null) {
      emit(
        LocationError(
          'A destination location is required before deleting this location',
        ),
      );
      add(LoadLocations());
      return;
    }

    final allItemIds = _itemRepo
        .getByLocationId(event.id)
        .map((item) => item.id)
        .toList();
    if (allItemIds.isNotEmpty) {
      await _itemRepo.moveItems(allItemIds, targetLoc.id);
    }

    await _repo.delete(event.id);
    await _imageService.deleteImagePath(location.photoPath);

    add(LoadLocations());
  }
}
