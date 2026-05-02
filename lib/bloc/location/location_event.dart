import '../../data/models/location.dart';

abstract class LocationEvent {}

class LoadLocations extends LocationEvent {}

class LoadLocationsBySpace extends LocationEvent {
  final String spaceId;

  LoadLocationsBySpace(this.spaceId);
}

class AddLocation extends LocationEvent {
  final String name;
  final String spaceId;
  final String? parentId;
  final int? icon;
  final int? color;
  final String? photoPath;

  AddLocation({
    required this.name,
    required this.spaceId,
    this.parentId,
    this.icon,
    this.color,
    this.photoPath,
  });
}

class UpdateLocation extends LocationEvent {
  final Location location;

  UpdateLocation(this.location);
}

class DeleteLocation extends LocationEvent {
  final String id;

  DeleteLocation(this.id);
}
