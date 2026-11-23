import 'package:bloc/bloc.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/item_repository.dart';
import 'category_event.dart';
import 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CategoryRepository _repo;
  final ItemRepository _itemRepo;

  CategoryBloc(this._repo, this._itemRepo) : super(CategoryInitial()) {
    on<LoadCategories>(_onLoad);
    on<AddCategory>(_onAdd);
    on<UpdateCategory>(_onUpdate);
    on<DeleteCategory>(_onDelete);
  }

  void _onLoad(LoadCategories event, Emitter<CategoryState> emit) {
    emit(CategoryLoading());
    try {
      final categories = _repo.getAll();
      emit(CategoriesLoaded(categories));
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }

  Future<void> _onAdd(AddCategory event, Emitter<CategoryState> emit) async {
    try {
      await _repo.create(name: event.name, parentId: event.parentId);
      emit(CategoryChanged());
      add(LoadCategories());
    } catch (error) {
      emit(CategoryError(error.toString()));
    }
  }

  Future<void> _onUpdate(
    UpdateCategory event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      await _repo.save(event.category);
      emit(CategoryChanged());
      add(LoadCategories());
    } catch (error) {
      emit(CategoryError(error.toString()));
    }
  }

  Future<void> _onDelete(
    DeleteCategory event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      final deletedIds = await _repo.delete(event.id);
      await _itemRepo.clearCategoryIds(deletedIds);
      emit(CategoryChanged());
      add(LoadCategories());
    } catch (error) {
      emit(CategoryError(error.toString()));
    }
  }
}
