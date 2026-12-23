import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

import '../../core/constants/hive_constants.dart';

part 'daily_suite_plan.g.dart';

@HiveType(typeId: kDailySuitePlanTypeId)
@JsonSerializable()
class DailySuitePlan extends HiveObject {
  DailySuitePlan({
    required this.id,
    required this.identity,
    required DateTime date,
    List<String>? itemIds,
    List<String>? checkedItemIds,
    this.schemaVersion = 2,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : date = DateTime(date.year, date.month, date.day),
       itemIds = itemIds ?? [],
       checkedItemIds = checkedItemIds ?? [],
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  @HiveField(0)
  final String id;

  @HiveField(1)
  String identity;

  @HiveField(2)
  DateTime date;

  @HiveField(3)
  /// Version 1 records contain suite IDs here; version 2 records contain item IDs.
  List<String> itemIds;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  DateTime updatedAt;

  @HiveField(6)
  int schemaVersion;

  @HiveField(7)
  List<String> checkedItemIds;

  factory DailySuitePlan.fromJson(Map<String, dynamic> json) =>
      _$DailySuitePlanFromJson(json);
  Map<String, dynamic> toJson() => _$DailySuitePlanToJson(this);
}
