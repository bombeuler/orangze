import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/constants/hive_constants.dart';

part 'location.g.dart';

@HiveType(typeId: kLocationTypeId)
@JsonSerializable()
class Location extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String spaceId;

  @HiveField(2)
  String? parentId;

  @HiveField(3)
  String name;

  @HiveField(4)
  int? icon;

  @HiveField(5)
  int? color;

  @HiveField(6)
  String? photoPath;

  @HiveField(7)
  int sortOrder;

  @HiveField(8)
  final DateTime createdAt;

  @HiveField(9)
  DateTime updatedAt;

  Location({
    required this.id,
    required this.spaceId,
    this.parentId,
    required this.name,
    this.icon,
    this.color,
    this.photoPath,
    this.sortOrder = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Location.fromJson(Map<String, dynamic> json) =>
      _$LocationFromJson(json);
  Map<String, dynamic> toJson() => _$LocationToJson(this);
}
