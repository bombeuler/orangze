// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'suite.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SuiteAdapter extends TypeAdapter<Suite> {
  @override
  final int typeId = 5;

  @override
  Suite read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Suite(
      id: fields[0] as String,
      name: fields[1] as String,
      memberItemIds: (fields[2] as List?)?.cast<String>(),
      coverItemId: fields[3] as String?,
      identity: fields[6] as String,
      createdAt: fields[4] as DateTime?,
      updatedAt: fields[5] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Suite obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.memberItemIds)
      ..writeByte(3)
      ..write(obj.coverItemId)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.updatedAt)
      ..writeByte(6)
      ..write(obj.identity);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SuiteAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Suite _$SuiteFromJson(Map<String, dynamic> json) => Suite(
      id: json['id'] as String,
      name: json['name'] as String,
      memberItemIds: (json['memberItemIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      coverItemId: json['coverItemId'] as String?,
      identity: json['identity'] as String? ?? '',
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$SuiteToJson(Suite instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'memberItemIds': instance.memberItemIds,
      'coverItemId': instance.coverItemId,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'identity': instance.identity,
    };
