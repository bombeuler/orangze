import '../../data/models/location.dart';

abstract class LocationState {}

class LocationInitial extends LocationState {}

class LocationLoading extends LocationState {}

class LocationsLoaded extends LocationState {
  final List<Location> locations;

  LocationsLoaded(this.locations);
}

class LocationError extends LocationState {
  final String message;

  LocationError(this.message);
}

class LocationSaved extends LocationState {}
