import 'package:bloc/bloc.dart';
import '../../core/utils/id_generator.dart';
import '../../data/models/item.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/repositories/location_repository.dart';
import '../../data/repositories/suite_repository.dart';
import 'item_event.dart';
import 'item_state.dart';

class ItemBloc extends Bloc<ItemEvent, ItemState> {
  final ItemRepository _repo;
  final LocationRepository _locationRepo;
  final SuiteRepository _suiteRepo;

  ItemBloc(this._repo, this._locationRepo, this._suiteRepo) : super(ItemInitial()) {
    on<LoadItems>(_onLoadItems);
    on<AddItem>(_onAddItem);
    on<UpdateItem>(_onUpdateItem);
    on<DeleteItem>(_onDeleteItem);
    on<MoveItem>(_onMoveItem);
    on<MoveItems>(_onMoveItems);
    on<SearchItems>(_onSearchItems);
    on<FilterItems>(_onFilterItems);
  }

  void _onLoadItems(LoadItems event, Emitter<ItemState> emit) {
    emit(ItemLoading());
    try {
      final items = _repo.getAll();
      emit(ItemsLoaded(items));
    } catch (e) {
      emit(ItemError(e.toString()));
    }
  }

  Future<void> _onAddItem(AddItem event, Emitter<ItemState> emit) async {
    final item = Item(
      id: event.id ?? generateId(),
      locationId: event.locationId,
      name: event.name,
      quantity: event.quantity,
      note: event.note,
      tags: event.tags,
      expiryDate: event.expiryDate,
      isFrequent: event.isFrequent,
      identity: event.identity,
    );
    await _repo.save(item);
    add(LoadItems());
  }

  Future<void> _onUpdateItem(UpdateItem event, Emitter<ItemState> emit) async {
    event.item.updatedAt = DateTime.now();
    await _repo.save(event.item);
    add(LoadItems());
  }

  Future<void> _onDeleteItem(DeleteItem event, Emitter<ItemState> emit) async {
    _suiteRepo.removeItemFromAllSuites(event.id);
    await _repo.delete(event.id);
    add(LoadItems());
  }

  Future<void> _onMoveItem(MoveItem event, Emitter<ItemState> emit) async {
    await _repo.moveItem(event.itemId, event.newLocationId);
    add(LoadItems());
  }

  Future<void> _onMoveItems(MoveItems event, Emitter<ItemState> emit) async {
    await _repo.moveItems(event.itemIds, event.newLocationId);
    add(LoadItems());
  }

  void _onSearchItems(SearchItems event, Emitter<ItemState> emit) {
    if (event.query.trim().isEmpty) {
      add(LoadItems());
      return;
    }
    final lower = event.query.toLowerCase();
    final allItems = _repo.getAll();
    final filtered = allItems.where((item) {
      return item.name.toLowerCase().contains(lower) ||
          (item.note?.toLowerCase().contains(lower) ?? false);
    }).toList();
    emit(ItemsLoaded(allItems, filteredItems: filtered, isFiltered: true));
  }

  void _onFilterItems(FilterItems event, Emitter<ItemState> emit) {
    var items = _repo.getAll();

    if (event.tagId != null) {
      items = items.where((item) => item.tags.contains(event.tagId)).toList();
    }

    if (event.spaceId != null) {
      final locIds = _locationRepo.getBySpaceId(event.spaceId!).map((l) => l.id).toSet();
      items = items.where((item) => locIds.contains(item.locationId)).toList();
    }

    if (event.showExpired == true) {
      final now = DateTime.now();
      items = items.where((item) =>
          item.expiryDate != null && item.expiryDate!.isBefore(now)).toList();
    }

    if (event.showExpiringSoon == true) {
      final now = DateTime.now();
      final soon = now.add(const Duration(days: 7));
      items = items.where((item) =>
          item.expiryDate != null &&
          item.expiryDate!.isAfter(now) &&
          item.expiryDate!.isBefore(soon)).toList();
    }

    emit(ItemsLoaded(_repo.getAll(), filteredItems: items, isFiltered: true));
  }
}
