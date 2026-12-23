import '../../data/models/suite.dart';

abstract class SuiteState {}

class SuiteInitial extends SuiteState {}

class SuiteLoading extends SuiteState {}

class SuitesLoaded extends SuiteState {
  final List<Suite> suites;

  SuitesLoaded(this.suites);
}

class SuiteError extends SuiteState {
  final String message;

  SuiteError(this.message);
}

class SuiteSaved extends SuiteState {}

class SuiteMembersMoved extends SuiteState {}
