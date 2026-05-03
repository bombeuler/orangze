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
    return _box.get('singleton');
  }

  Future<void> save(AppSettings settings) =>
      _box.put('singleton', settings);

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
    settings.identities = identities;
    await save(settings);
  }

  Future<void> updateActiveIdentity(String? identity) async {
    final settings = get() ?? AppSettings();
    settings.activeIdentity = identity;
    await save(settings);
  }

  Future<void> updateThemeColor(int index) async {
    final settings = get() ?? AppSettings();
    settings.themeColorIndex = index;
    await save(settings);
  }
}
