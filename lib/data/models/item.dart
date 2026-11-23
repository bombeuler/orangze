import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/constants/hive_constants.dart';

part 'item.g.dart';

@HiveType(typeId: kItemTypeId)
@JsonSerializable()
class Item extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String locationId;

  @HiveField(2)
  String name;

  @HiveField(3)
  int quantity;

  @HiveField(4)
  String? note;

  @HiveField(5)
  List<String> tags;

  @HiveField(6)
  DateTime? expiryDate;

  @HiveField(7)
  bool isFrequent;

  @HiveField(8)
  final DateTime createdAt;

  @HiveField(9)
  DateTime updatedAt;

  @HiveField(10)
  String? identity;

  @HiveField(11)
  String? categoryId;

  Item({
    required this.id,
    required this.locationId,
    required this.name,
    this.quantity = 1,
    this.note,
    List<String>? tags,
    this.expiryDate,
    this.isFrequent = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.identity,
    this.categoryId,
  }) : tags = tags ?? [],
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Item.fromJson(Map<String, dynamic> json) => _$ItemFromJson(json);
  Map<String, dynamic> toJson() => _$ItemToJson(this);
}
