import '../../data/models/tag.dart';

abstract class TagState {}

class TagInitial extends TagState {}

class TagLoading extends TagState {}

class TagsLoaded extends TagState {
  final List<Tag> tags;

  TagsLoaded(this.tags);
}

class TagChanged extends TagState {}

class TagError extends TagState {
  final String message;

  TagError(this.message);
}
