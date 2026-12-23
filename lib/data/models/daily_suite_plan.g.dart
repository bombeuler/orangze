// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_suite_plan.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DailySuitePlanAdapter extends TypeAdapter<DailySuitePlan> {
  @override
  final int typeId = 9;

  @override
  DailySuitePlan read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailySuitePlan(
      id: fields[0] as String,
      identity: fields[1] as String,
      date: fields[2] as DateTime,
      itemIds: (fields[3] as List?)?.cast<String>(),
      checkedItemIds: (fields[7] as List?)?.cast<String>(),
      schemaVersion: fields[6] as int,
      createdAt: fields[4] as DateTime?,
      updatedAt: fields[5] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, DailySuitePlan obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.identity)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.itemIds)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.updatedAt)
      ..writeByte(6)
      ..write(obj.schemaVersion)
      ..writeByte(7)
      ..write(obj.checkedItemIds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailySuitePlanAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DailySuitePlan _$DailySuitePlanFromJson(Map<String, dynamic> json) =>
    DailySuitePlan(
      id: json['id'] as String,
      identity: json['identity'] as String,
      date: DateTime.parse(json['date'] as String),
      itemIds:
          (json['itemIds'] as List<dynamic>?)?.map((e) => e as String).toList(),
      checkedItemIds: (json['checkedItemIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 2,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$DailySuitePlanToJson(DailySuitePlan instance) =>
    <String, dynamic>{
      'id': instance.id,
      'identity': instance.identity,
      'date': instance.date.toIso8601String(),
      'itemIds': instance.itemIds,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'schemaVersion': instance.schemaVersion,
      'checkedItemIds': instance.checkedItemIds,
    };
