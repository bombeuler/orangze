import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/constants/hive_constants.dart';

part 'app_settings.g.dart';

@HiveType(typeId: kAppSettingsTypeId)
@JsonSerializable()
class AppSettings extends HiveObject {
  @HiveField(0)
  int themeMode; // 0=system, 1=light, 2=dark

  @HiveField(1)
  String? defaultSpaceId;

  @HiveField(2)
  String? lastUsedLocationId;

  @HiveField(3)
  String? locale; // 'en' or 'zh'

  @HiveField(4)
  List<String> identities;

  @HiveField(5)
  String? activeIdentity;

  @HiveField(6)
  int themeColorIndex; // palette index, 0-7

  AppSettings({
    this.themeMode = 0,
    this.defaultSpaceId,
    this.lastUsedLocationId,
    this.locale,
    List<String>? identities,
    this.activeIdentity,
    this.themeColorIndex = 0,
  }) : identities = identities ?? ['\u6211']; // 我

  factory AppSettings.fromJson(Map<String, dynamic> json) => _$AppSettingsFromJson(json);
  Map<String, dynamic> toJson() => _$AppSettingsToJson(this);
}
