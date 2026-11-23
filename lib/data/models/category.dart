import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/constants/hive_constants.dart';

part 'category.g.dart';

@HiveType(typeId: kCategoryTypeId)
@JsonSerializable()
class Category extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? parentId;

  @HiveField(3)
  int sortOrder;

  Category({
    required this.id,
    required this.name,
    this.parentId,
    this.sortOrder = 0,
  });

  factory Category.fromJson(Map<String, dynamic> json) =>
      _$CategoryFromJson(json);
  Map<String, dynamic> toJson() => _$CategoryToJson(this);
}
