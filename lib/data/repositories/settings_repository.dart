import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/hive_constants.dart';
import '../models/app_settings.dart';

class SettingsRepository {
  Box<AppSettings> get _box => Hive.box<AppSettings>(kSettingsBox);

  AppSettings? get() {
    if (_box.isEmpty) {
      final settings = AppSettings();
      _box.put('singleton', settings);
      return settings;
    }
    final settings = _box.get('singleton');
    if (settings != null && _normalize(settings)) {
      _box.put('singleton', settings);
    }
    return settings;
  }

  bool _normalize(AppSettings settings) {
    var changed = false;
    final identities = <String>[];
    final avatars = <String?>[];
    final themeColorIndexes = <int>[];
    final itemGridViews = <bool>[];
    final seen = <String>{};
    for (var index = 0; index < settings.identities.length; index++) {
      final identity = settings.identities[index];
      final normalized = identity.trim();
      if (normalized.isEmpty || !seen.add(normalized)) {
        changed = true;
        continue;
      }
      identities.add(normalized);
      avatars.add(
        index < settings.identityAvatars.length
            ? settings.identityAvatars[index]
            : null,
      );
      themeColorIndexes.add(
        index < settings.identityThemeColorIndexes.length
            ? settings.identityThemeColorIndexes[index]
            : settings.themeColorIndex,
      );
      itemGridViews.add(
        index < settings.identityItemGridViews.length
            ? settings.identityItemGridViews[index]
            : false,
      );
      changed |= normalized != identity;
    }
    if (identities.isEmpty) {
      identities.add('我');
      avatars.add(null);
      themeColorIndexes.add(settings.themeColorIndex);
      itemGridViews.add(false);
      changed = true;
    }
    if (identities.length != settings.identities.length ||
        !identities.every(
          (identity) => settings.identities.contains(identity),
        )) {
      settings.identities = identities;
      changed = true;
    }

    if (avatars.length > identities.length) {
      avatars.removeRange(identities.length, avatars.length);
      changed = true;
    }
    while (avatars.length < identities.length) {
      avatars.add(null);
      changed = true;
    }
    if (settings.identityAvatars.length != avatars.length ||
        !settings.identityAvatars.asMap().entries.every(
          (entry) =>
              entry.key < avatars.length && avatars[entry.key] == entry.value,
        )) {
      settings.identityAvatars = avatars;
      changed = true;
    }
    if (settings.identityThemeColorIndexes.length != identities.length ||
        !settings.identityThemeColorIndexes.asMap().entries.every(
          (entry) =>
              entry.key < themeColorIndexes.length &&
              themeColorIndexes[entry.key] == entry.value,
        )) {
      settings.identityThemeColorIndexes = themeColorIndexes;
      changed = true;
    }
    if (settings.identityItemGridViews.length != identities.length ||
        !settings.identityItemGridViews.asMap().entries.every(
          (entry) =>
              entry.key < itemGridViews.length &&
              itemGridViews[entry.key] == entry.value,
        )) {
      settings.identityItemGridViews = itemGridViews;
      changed = true;
    }
    if (!identities.contains(settings.activeIdentity)) {
      settings.activeIdentity = identities.first;
      changed = true;
    }
    return changed;
  }

  Future<void> save(AppSettings settings) => _box.put('singleton', settings);

  Future<void> updateThemeMode(int themeMode) async {
    final settings = get() ?? AppSettings();
    settings.themeMode = themeMode;
    await save(settings);
  }

  Future<void> updateLocale(String locale) async {
    final settings = get() ?? AppSettings();
    settings.locale = locale;
    await save(settings);
  }

  Future<void> updateLastUsedLocation(String? locationId) async {
    final settings = get() ?? AppSettings();
    settings.lastUsedLocationId = locationId;
    await save(settings);
  }

  Future<void> updateIdentities(List<String> identities) async {
    final settings = get() ?? AppSettings();
    final normalized = identities.map((identity) => identity.trim()).toList();
    await updateIdentitiesWithAvatarsAndThemeColors(
      normalized,
      _resizeList(settings.identityAvatars, normalized.length, null),
      _resizeList(
        settings.identityThemeColorIndexes,
        normalized.length,
        settings.themeColorIndex,
      ),
      _resizeList(settings.identityItemGridViews, normalized.length, false),
    );
  }

  List<T> _resizeList<T>(List<T> values, int length, T fallback) {
    final resized = values.take(length).toList();
    while (resized.length < length) {
      resized.add(fallback);
    }
    return resized;
  }

  Future<void> updateIdentitiesWithAvatars(
    List<String> identities,
    List<String?> avatars,
  ) async {
    final settings = get() ?? AppSettings();
    await updateIdentitiesWithAvatarsAndThemeColors(
      identities,
      avatars,
      List<int>.from(settings.identityThemeColorIndexes),
    );
  }

  Future<void> updateIdentitiesWithAvatarsAndThemeColors(
    List<String> identities,
    List<String?> avatars,
    List<int> themeColorIndexes, [
    List<bool>? itemGridViews,
  ]) async {
    final settings = get() ?? AppSettings();
    settings.identities = identities;
    settings.identityAvatars = avatars;
    settings.identityThemeColorIndexes = themeColorIndexes;
    settings.identityItemGridViews =
        itemGridViews ?? List<bool>.from(settings.identityItemGridViews);
    await save(settings);
  }

  Future<void> updateActiveIdentity(String? identity) async {
    final settings = get() ?? AppSettings();
    if (identity != null && !settings.identities.contains(identity)) {
      throw ArgumentError.value(identity, 'identity', 'Unknown identity');
    }
    settings.activeIdentity = identity;
    settings.themeColorIndex = settings.themeColorIndexFor(identity);
    await save(settings);
  }

  Future<void> updateThemeColor(int index) async {
    final settings = get() ?? AppSettings();
    final identityIndex = settings.activeIdentity == null
        ? -1
        : settings.identities.indexOf(settings.activeIdentity!);
    if (identityIndex >= 0) {
      settings.identityThemeColorIndexes[identityIndex] = index;
    }
    settings.themeColorIndex = index;
    await save(settings);
  }

  Future<void> updateItemGridView(bool enabled) async {
    final settings = get() ?? AppSettings();
    final identityIndex = settings.activeIdentity == null
        ? -1
        : settings.identities.indexOf(settings.activeIdentity!);
    if (identityIndex < 0) return;
    settings.identityItemGridViews[identityIndex] = enabled;
    await save(settings);
  }
}
