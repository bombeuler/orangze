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
  int themeColorIndex; // Legacy palette index, retained for migration.

  @HiveField(7)
  List<String?> identityAvatars;

  @HiveField(8)
  List<int> identityThemeColorIndexes;

  @HiveField(9)
  List<bool> identityItemGridViews;

  AppSettings({
    this.themeMode = 0,
    this.defaultSpaceId,
    this.lastUsedLocationId,
    this.locale,
    List<String>? identities,
    this.activeIdentity,
    this.themeColorIndex = 0,
    List<String?>? identityAvatars,
    List<int>? identityThemeColorIndexes,
    List<bool>? identityItemGridViews,
  }) : identities = identities ?? ['\u6211'], // 我
       identityAvatars = identityAvatars ?? [null],
       identityThemeColorIndexes = identityThemeColorIndexes ?? const [],
       identityItemGridViews = identityItemGridViews ?? const [];

  int themeColorIndexFor(String? identity) {
    final selectedIdentity = identity ?? activeIdentity;
    final index = selectedIdentity == null
        ? -1
        : identities.indexOf(selectedIdentity);
    return index >= 0 && index < identityThemeColorIndexes.length
        ? identityThemeColorIndexes[index]
        : themeColorIndex;
  }

  bool itemGridViewFor(String? identity) {
    final index = identities.indexOf(identity ?? activeIdentity ?? '');
    return index >= 0 && index < identityItemGridViews.length
        ? identityItemGridViews[index]
        : false;
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsFromJson(json);
  Map<String, dynamic> toJson() => _$AppSettingsToJson(this);
}
