import 'package:bloc/bloc.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/repositories/tag_repository.dart';
import 'tag_event.dart';
import 'tag_state.dart';

class TagBloc extends Bloc<TagEvent, TagState> {
  final TagRepository _repo;
  final ItemRepository _itemRepo;

  TagBloc(this._repo, this._itemRepo) : super(TagInitial()) {
    on<LoadTags>(_onLoadTags);
    on<AddTag>(_onAddTag);
    on<UpdateTag>(_onUpdateTag);
    on<DeleteTag>(_onDeleteTag);
  }

  void _onLoadTags(LoadTags event, Emitter<TagState> emit) {
    emit(TagLoading());
    try {
      final tags = _repo.getAll();
      emit(TagsLoaded(tags));
    } catch (e) {
      emit(TagError(e.toString()));
    }
  }

  Future<void> _onAddTag(AddTag event, Emitter<TagState> emit) async {
    try {
      await _repo.create(
        name: event.name,
        color: event.color,
        icon: event.icon,
      );
      emit(TagChanged());
      add(LoadTags());
    } catch (error) {
      emit(TagError(error.toString()));
    }
  }

  Future<void> _onUpdateTag(UpdateTag event, Emitter<TagState> emit) async {
    try {
      await _repo.save(event.tag);
      emit(TagChanged());
      add(LoadTags());
    } catch (error) {
      emit(TagError(error.toString()));
    }
  }

  Future<void> _onDeleteTag(DeleteTag event, Emitter<TagState> emit) async {
    try {
      await _itemRepo.removeTagId(event.id);
      await _repo.delete(event.id);
      emit(TagChanged());
      add(LoadTags());
    } catch (error) {
      emit(TagError(error.toString()));
    }
  }
}
