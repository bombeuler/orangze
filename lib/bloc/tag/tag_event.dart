import '../../data/models/tag.dart';

abstract class TagEvent {}

class LoadTags extends TagEvent {}

class AddTag extends TagEvent {
  final String name;
  final int color;
  final int? icon;

  AddTag(this.name, this.color, [this.icon]);
}

class UpdateTag extends TagEvent {
  final Tag tag;

  UpdateTag(this.tag);
}

class DeleteTag extends TagEvent {
  final String id;

  DeleteTag(this.id);
}
