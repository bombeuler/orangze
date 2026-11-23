import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/constants/hive_constants.dart';

part 'suite.g.dart';

@HiveType(typeId: kSuiteTypeId)
@JsonSerializable()
class Suite extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  List<String> memberItemIds;

  @HiveField(3)
  String? coverItemId;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  DateTime updatedAt;

  @HiveField(6)
  String identity;

  Suite({
    required this.id,
    required this.name,
    List<String>? memberItemIds,
    this.coverItemId,
    this.identity = '',
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : memberItemIds = memberItemIds ?? [],
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Suite.fromJson(Map<String, dynamic> json) => _$SuiteFromJson(json);
  Map<String, dynamic> toJson() => _$SuiteToJson(this);
}
