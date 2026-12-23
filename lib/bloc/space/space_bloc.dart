import 'package:bloc/bloc.dart';
import '../../core/utils/id_generator.dart';
import '../../data/models/space.dart';
import '../../data/models/location.dart';
import '../../data/repositories/space_repository.dart';
import '../../data/repositories/location_repository.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/services/image_service.dart';
import 'space_event.dart';
import 'space_state.dart';

class SpaceBloc extends Bloc<SpaceEvent, SpaceState> {
  final SpaceRepository _spaceRepo;
  final LocationRepository _locationRepo;
  final ItemRepository _itemRepo;
  final SettingsRepository _settingsRepo;
  final ImageService _imageService;

  SpaceBloc(
    this._spaceRepo,
    this._locationRepo,
    this._itemRepo,
    this._settingsRepo, [
    ImageService? imageService,
  ]) : _imageService = imageService ?? ImageService(),
       super(SpaceInitial()) {
    on<LoadSpaces>(_onLoadSpaces);
    on<AddSpace>(_onAddSpace);
    on<UpdateSpace>(_onUpdateSpace);
    on<DeleteSpace>(_onDeleteSpace);
  }

  void _onLoadSpaces(LoadSpaces event, Emitter<SpaceState> emit) {
    emit(SpaceLoading());
    try {
      final spaces = _spaceRepo.getAll();
      emit(SpacesLoaded(spaces));
    } catch (e) {
      emit(SpaceError(e.toString()));
    }
  }

  Future<void> _onAddSpace(AddSpace event, Emitter<SpaceState> emit) async {
    try {
      final space = Space(
        id: generateId(),
        name: event.name,
        icon: event.icon,
        color: event.color,
        photoPath: event.photoPath,
      );
      await _spaceRepo.save(space);
      await _locationRepo.save(
        Location(
          id: generateId(),
          spaceId: space.id,
          name: '未归类',
          sortOrder: 0,
        ),
      );
      emit(SpaceSaved());
      add(LoadSpaces());
    } catch (e) {
      emit(SpaceError(e.toString()));
    }
  }

  Future<void> _onUpdateSpace(
    UpdateSpace event,
    Emitter<SpaceState> emit,
  ) async {
    try {
      event.space.updatedAt = DateTime.now();
      await _spaceRepo.save(event.space);
      emit(SpaceSaved());
      add(LoadSpaces());
    } catch (e) {
      emit(SpaceError(e.toString()));
    }
  }

  Future<void> _onDeleteSpace(
    DeleteSpace event,
    Emitter<SpaceState> emit,
  ) async {
    final settings = _settingsRepo.get();
    final defaultSpaceId = settings?.defaultSpaceId;

    if (event.id == defaultSpaceId) {
      emit(SpaceError('Cannot delete the default space'));
      add(LoadSpaces());
      return;
    }

    if (defaultSpaceId == null) {
      emit(SpaceError('A default space is required before deleting a space'));
      add(LoadSpaces());
      return;
    }

    final defaultLocations = _locationRepo.getBySpaceId(defaultSpaceId);
    if (defaultLocations.isEmpty) {
      emit(
        SpaceError(
          'A destination location is required before deleting a space',
        ),
      );
      add(LoadSpaces());
      return;
    }

    final targetLoc = defaultLocations.first;
    final space = _spaceRepo.getById(event.id);
    final locations = _locationRepo.getBySpaceId(event.id);
    final photoPaths = <String?>[
      space?.photoPath,
      ...locations.map((loc) => loc.photoPath),
    ];
    final allItemIds = <String>[];
    for (final loc in locations) {
      for (final item in _itemRepo.getByLocationId(loc.id)) {
        allItemIds.add(item.id);
      }
    }

    if (allItemIds.isNotEmpty) {
      await _itemRepo.moveItems(allItemIds, targetLoc.id);
    }
    await _locationRepo.deleteBySpaceId(event.id);
    await _spaceRepo.delete(event.id);
    for (final path in photoPaths) {
      await _imageService.deleteImagePath(path);
    }
    add(LoadSpaces());
  }
}
