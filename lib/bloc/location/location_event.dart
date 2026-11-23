abstract class LocationEvent {}

class LoadLocations extends LocationEvent {}

class AddLocation extends LocationEvent {
  final String name;
  final String spaceId;
  final int? icon;
  final int? color;
  final String? photoPath;

  AddLocation({
    required this.name,
    required this.spaceId,
    this.icon,
    this.color,
    this.photoPath,
  });
}

class UpdateLocation extends LocationEvent {
  final String id;
  final String name;
  final int? icon;
  final int? color;
  final String? photoPath;

  UpdateLocation({
    required this.id,
    required this.name,
    this.icon,
    this.color,
    this.photoPath,
  });
}

class DeleteLocation extends LocationEvent {
  final String id;

  DeleteLocation(this.id);
}
