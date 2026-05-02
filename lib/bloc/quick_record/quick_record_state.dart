class QuickRecordState {
  final String? lastUsedLocationId;

  const QuickRecordState({this.lastUsedLocationId});

  QuickRecordState.initial() : lastUsedLocationId = null;

  QuickRecordState copyWith({String? lastUsedLocationId}) {
    return QuickRecordState(
      lastUsedLocationId: lastUsedLocationId ?? this.lastUsedLocationId,
    );
  }
}
