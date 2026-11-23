import '../../data/models/space.dart';

abstract class SpaceState {}

class SpaceInitial extends SpaceState {}

class SpaceLoading extends SpaceState {}

class SpacesLoaded extends SpaceState {
  final List<Space> spaces;

  SpacesLoaded(this.spaces);
}

class SpaceError extends SpaceState {
  final String message;

  SpaceError(this.message);
}

class SpaceSaved extends SpaceState {}
