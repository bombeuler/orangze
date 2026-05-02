import '../../data/models/suite.dart';

abstract class SuiteEvent {}

class LoadSuites extends SuiteEvent {}

class AddSuite extends SuiteEvent {
  final String name;
  final List<String> memberItemIds;
  final String? coverItemId;

  AddSuite({
    required this.name,
    this.memberItemIds = const [],
    this.coverItemId,
  });
}

class UpdateSuite extends SuiteEvent {
  final Suite suite;

  UpdateSuite(this.suite);
}

class DeleteSuite extends SuiteEvent {
  final String id;

  DeleteSuite(this.id);
}

class MoveSuiteMembers extends SuiteEvent {
  final String suiteId;
  final String newLocationId;

  MoveSuiteMembers(this.suiteId, this.newLocationId);
}
