abstract class QuickRecordEvent {}

class SetLastUsedLocation extends QuickRecordEvent {
  final String? locationId;

  SetLastUsedLocation(this.locationId);
}

class ClearLastUsed extends QuickRecordEvent {}
