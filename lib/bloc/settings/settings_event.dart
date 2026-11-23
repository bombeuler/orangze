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

class SwitchActiveIdentity extends SettingsEvent {
  final String? identity;

  SwitchActiveIdentity(this.identity);
}

class UpdateIdentities extends SettingsEvent {
  final List<String> identities;
  final List<String?>? avatars;

  UpdateIdentities(this.identities, [this.avatars]);
}

class UpdateThemeColor extends SettingsEvent {
  final int index;
  UpdateThemeColor(this.index);
}

class UpdateItemGridView extends SettingsEvent {
  UpdateItemGridView(this.enabled);

  final bool enabled;
}
