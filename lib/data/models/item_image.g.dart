// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_image.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ItemImageAdapter extends TypeAdapter<ItemImage> {
  @override
  final int typeId = 3;

  @override
  ItemImage read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ItemImage(
      id: fields[0] as String,
      itemId: fields[1] as String,
      filePath: fields[2] as String,
      sortOrder: fields[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ItemImage obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.itemId)
      ..writeByte(2)
      ..write(obj.filePath)
      ..writeByte(3)
      ..write(obj.sortOrder);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ItemImageAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ItemImage _$ItemImageFromJson(Map<String, dynamic> json) => ItemImage(
      id: json['id'] as String,
      itemId: json['itemId'] as String,
      filePath: json['filePath'] as String,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$ItemImageToJson(ItemImage instance) => <String, dynamic>{
      'id': instance.id,
      'itemId': instance.itemId,
      'filePath': instance.filePath,
      'sortOrder': instance.sortOrder,
    };
