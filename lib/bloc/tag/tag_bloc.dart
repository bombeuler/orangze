import 'package:bloc/bloc.dart';
import '../../core/utils/id_generator.dart';
import '../../data/models/tag.dart';
import '../../data/repositories/tag_repository.dart';
import 'tag_event.dart';
import 'tag_state.dart';

class TagBloc extends Bloc<TagEvent, TagState> {
  final TagRepository _repo;

  TagBloc(this._repo) : super(TagInitial()) {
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
    final tag = Tag(
      id: generateId(),
      name: event.name,
      color: event.color,
      icon: event.icon,
    );
    await _repo.save(tag);
    add(LoadTags());
  }

  Future<void> _onUpdateTag(UpdateTag event, Emitter<TagState> emit) async {
    await _repo.save(event.tag);
    add(LoadTags());
  }

  Future<void> _onDeleteTag(DeleteTag event, Emitter<TagState> emit) async {
    await _repo.delete(event.id);
    add(LoadTags());
  }
}
