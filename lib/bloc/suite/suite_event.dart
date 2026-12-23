abstract class SuiteEvent {}

class LoadSuites extends SuiteEvent {}

class AddSuite extends SuiteEvent {
  final String name;
  final List<String> memberItemIds;
  final String? coverItemId;
  final String identity;

  AddSuite({
    required this.name,
    this.memberItemIds = const [],
    this.coverItemId,
    required this.identity,
  });
}

class UpdateSuite extends SuiteEvent {
  final String id;
  final String name;
  final List<String> memberItemIds;
  final String? coverItemId;

  UpdateSuite({
    required this.id,
    required this.name,
    required this.memberItemIds,
    this.coverItemId,
  });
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

class SetDailyBagItems extends SuiteEvent {
  final String identity;
  final DateTime date;
  final List<String> itemIds;

  SetDailyBagItems({
    required this.identity,
    required this.date,
    required this.itemIds,
  });
}

class ToggleDailyBagItemChecked extends SuiteEvent {
  final String identity;
  final DateTime date;
  final String itemId;

  ToggleDailyBagItemChecked({
    required this.identity,
    required this.date,
    required this.itemId,
  });
}

class ResetDailyBagChecks extends SuiteEvent {
  final String identity;
  final DateTime date;

  ResetDailyBagChecks({required this.identity, required this.date});
}

class CopyDailyBagFromDate extends SuiteEvent {
  final String identity;
  final DateTime sourceDate;
  final DateTime targetDate;

  CopyDailyBagFromDate({
    required this.identity,
    required this.sourceDate,
    required this.targetDate,
  });
}
