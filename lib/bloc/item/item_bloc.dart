import 'package:bloc/bloc.dart';
import '../../core/utils/id_generator.dart';
import '../../data/models/item.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/location_repository.dart';
import '../../data/repositories/suite_repository.dart';
import '../../data/repositories/daily_suite_plan_repository.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../data/services/image_service.dart';
import '../../data/services/item_bulk_service.dart';
import 'item_event.dart';
import 'item_state.dart';

class ItemBloc extends Bloc<ItemEvent, ItemState> {
  final ItemRepository _repo;
  final LocationRepository _locationRepo;
  final SuiteRepository _suiteRepo;
  final DailySuitePlanRepository _dailyPlanRepo;
  final ItemBulkService _bulkService;

  ItemBloc(
    this._repo,
    this._locationRepo,
    this._suiteRepo,
    this._dailyPlanRepo, [
    ReminderRepository? reminderRepo,
    CategoryRepository? categoryRepo,
    ImageService? imageService,
  ]) : _bulkService = ItemBulkService(
         _repo,
         _locationRepo,
         categoryRepo ?? CategoryRepository(),
         _suiteRepo,
         _dailyPlanRepo,
         reminderRepo ?? ReminderRepository(),
         imageService ?? ImageService(),
       ),
       super(ItemInitial()) {
    on<LoadItems>(_onLoadItems);
    on<AddItem>(_onAddItem);
    on<UpdateItem>(_onUpdateItem);
    on<DeleteItem>(_onDeleteItem);
    on<DeleteItems>(_onDeleteItems);
    on<MoveItem>(_onMoveItem);
    on<MoveItems>(_onMoveItems);
    on<CategorizeItems>(_onCategorizeItems);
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
    try {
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
        categoryId: event.categoryId,
      );
      await _repo.save(item);
      emit(ItemSaved());
      add(LoadItems());
    } catch (e) {
      emit(ItemError(e.toString()));
    }
  }

  Future<void> _onUpdateItem(UpdateItem event, Emitter<ItemState> emit) async {
    try {
      if (event.previousIdentity != null &&
          event.previousIdentity != event.item.identity) {
        await _suiteRepo.removeItemFromAllSuites(event.item.id);
        if (event.item.identity == null) {
          await _dailyPlanRepo.removeItemFromAllPlans(event.item.id);
        } else {
          await _dailyPlanRepo.moveItemToIdentity(
            event.item.id,
            event.previousIdentity!,
            event.item.identity!,
          );
        }
      }
      event.item.updatedAt = DateTime.now();
      await _repo.save(event.item);
      emit(ItemSaved());
      add(LoadItems());
    } catch (e) {
      emit(ItemError(e.toString()));
    }
  }

  Future<void> _onDeleteItem(DeleteItem event, Emitter<ItemState> emit) async {
    await _onDeleteItems(DeleteItems([event.id]), emit);
  }

  Future<void> _onDeleteItems(
    DeleteItems event,
    Emitter<ItemState> emit,
  ) async {
    try {
      final result = await _bulkService.deleteItems(event.itemIds);
      emit(
        ItemOperationCompleted(ItemOperation.deleted, result.deletedIds.length),
      );
      add(LoadItems());
    } catch (e) {
      emit(ItemError(e.toString()));
    }
  }

  Future<void> _onMoveItem(MoveItem event, Emitter<ItemState> emit) async {
    await _onMoveItems(MoveItems([event.itemId], event.newLocationId), emit);
  }

  Future<void> _onMoveItems(MoveItems event, Emitter<ItemState> emit) async {
    try {
      final result = await _bulkService.moveItems(
        event.itemIds,
        event.newLocationId,
      );
      emit(ItemOperationCompleted(ItemOperation.moved, result.movedIds.length));
      add(LoadItems());
    } catch (e) {
      emit(ItemError(e.toString()));
    }
  }

  Future<void> _onCategorizeItems(
    CategorizeItems event,
    Emitter<ItemState> emit,
  ) async {
    try {
      final result = await _bulkService.categorizeItems(
        event.itemIds,
        event.categoryId,
      );
      emit(
        ItemOperationCompleted(
          ItemOperation.categorized,
          result.categorizedIds.length,
        ),
      );
      add(LoadItems());
    } catch (e) {
      emit(ItemError(e.toString()));
    }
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
      final locIds = _locationRepo
          .getBySpaceId(event.spaceId!)
          .map((l) => l.id)
          .toSet();
      items = items.where((item) => locIds.contains(item.locationId)).toList();
    }

    if (event.showExpired == true) {
      final now = DateTime.now();
      items = items
          .where(
            (item) => item.expiryDate != null && item.expiryDate!.isBefore(now),
          )
          .toList();
    }

    if (event.showExpiringSoon == true) {
      final now = DateTime.now();
      final soon = now.add(const Duration(days: 7));
      items = items
          .where(
            (item) =>
                item.expiryDate != null &&
                item.expiryDate!.isAfter(now) &&
                item.expiryDate!.isBefore(soon),
          )
          .toList();
    }

    emit(ItemsLoaded(_repo.getAll(), filteredItems: items, isFiltered: true));
  }
}
