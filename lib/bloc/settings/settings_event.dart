abstract class SettingsEvent {}

class LoadSettings extends SettingsEvent {}

class UpdateThemeMode extends SettingsEvent {
  final int themeMode; // 0=system, 1=light, 2=dark

  UpdateThemeMode(this.themeMode);
}

class UpdateLocale extends SettingsEvent {
  final String locale;

  UpdateLocale(this.locale);
}

class UpdateLastUsedLocation extends SettingsEvent {
  final String? locationId;

  UpdateLastUsedLocation(this.locationId);
}
