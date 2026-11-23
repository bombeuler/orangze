import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/constants/hive_constants.dart';

part 'item_image.g.dart';

@HiveType(typeId: kItemImageTypeId)
@JsonSerializable()
class ItemImage extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String itemId;

  @HiveField(2)
  String filePath;

  @HiveField(3)
  int sortOrder;

  ItemImage({
    required this.id,
    required this.itemId,
    required this.filePath,
    this.sortOrder = 0,
  });

  factory ItemImage.fromJson(Map<String, dynamic> json) =>
      _$ItemImageFromJson(json);
  Map<String, dynamic> toJson() => _$ItemImageToJson(this);
}
