// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final int typeId = 7;

  @override
  AppSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppSettings(
      themeMode: fields[0] as int,
      defaultSpaceId: fields[1] as String?,
      lastUsedLocationId: fields[2] as String?,
      locale: fields[3] as String?,
      identities: (fields[4] as List?)?.cast<String>() ?? ['我'],
      activeIdentity: fields[5] as String?,
      themeColorIndex: fields[6] as int? ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.themeMode)
      ..writeByte(1)
      ..write(obj.defaultSpaceId)
      ..writeByte(2)
      ..write(obj.lastUsedLocationId)
      ..writeByte(3)
      ..write(obj.locale)
      ..writeByte(4)
      ..write(obj.identities)
      ..writeByte(5)
      ..write(obj.activeIdentity)
      ..writeByte(6)
      ..write(obj.themeColorIndex);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppSettings _$AppSettingsFromJson(Map<String, dynamic> json) => AppSettings(
      themeMode: (json['themeMode'] as num?)?.toInt() ?? 0,
      defaultSpaceId: json['defaultSpaceId'] as String?,
      lastUsedLocationId: json['lastUsedLocationId'] as String?,
      locale: json['locale'] as String?,
      identities: (json['identities'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList(),
      activeIdentity: json['activeIdentity'] as String?,
      themeColorIndex: (json['themeColorIndex'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$AppSettingsToJson(AppSettings instance) =>
    <String, dynamic>{
      'themeMode': instance.themeMode,
      'defaultSpaceId': instance.defaultSpaceId,
      'lastUsedLocationId': instance.lastUsedLocationId,
      'locale': instance.locale,
      'identities': instance.identities,
      'activeIdentity': instance.activeIdentity,
      'themeColorIndex': instance.themeColorIndex,
    };
