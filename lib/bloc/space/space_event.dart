import '../../data/models/space.dart';

abstract class SpaceEvent {}

class LoadSpaces extends SpaceEvent {}

class AddSpace extends SpaceEvent {
  final String name;
  final int icon;
  final int color;
  final String? photoPath;

  AddSpace(this.name, this.icon, this.color, [this.photoPath]);
}

class UpdateSpace extends SpaceEvent {
  final Space space;

  UpdateSpace(this.space);
}

class DeleteSpace extends SpaceEvent {
  final String id;

  DeleteSpace(this.id);
}
