import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/constants/hive_constants.dart';

part 'reminder.g.dart';

@HiveType(typeId: kReminderTypeId)
@JsonSerializable()
class Reminder extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String? itemId;

  @HiveField(2)
  String title;

  @HiveField(3)
  String? note;

  @HiveField(4)
  DateTime remindAt;

  @HiveField(5)
  bool isCustom;

  @HiveField(6)
  bool isCompleted;

  @HiveField(7)
  final DateTime createdAt;

  Reminder({
    required this.id,
    this.itemId,
    required this.title,
    this.note,
    required this.remindAt,
    this.isCustom = true,
    this.isCompleted = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Reminder.fromJson(Map<String, dynamic> json) =>
      _$ReminderFromJson(json);
  Map<String, dynamic> toJson() => _$ReminderToJson(this);
}
