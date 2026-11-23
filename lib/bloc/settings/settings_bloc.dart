import 'package:bloc/bloc.dart';
import '../../data/repositories/settings_repository.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository _repo;

  SettingsBloc(this._repo) : super(SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<UpdateThemeMode>(_onUpdateThemeMode);
    on<UpdateLocale>(_onUpdateLocale);
    on<UpdateLastUsedLocation>(_onUpdateLastUsedLocation);
    on<SwitchActiveIdentity>(_onSwitchActiveIdentity);
    on<UpdateIdentities>(_onUpdateIdentities);
    on<UpdateThemeColor>(_onUpdateThemeColor);
    on<UpdateItemGridView>(_onUpdateItemGridView);
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    final settings = _repo.get();
    if (settings != null) {
      emit(SettingsLoaded(settings));
    }
  }

  Future<void> _onUpdateThemeMode(
    UpdateThemeMode event,
    Emitter<SettingsState> emit,
  ) async {
    await _repo.updateThemeMode(event.themeMode);
    final settings = _repo.get();
    if (settings != null) {
      emit(SettingsLoaded(settings));
    }
  }

  Future<void> _onUpdateLocale(
    UpdateLocale event,
    Emitter<SettingsState> emit,
  ) async {
    await _repo.updateLocale(event.locale);
    final settings = _repo.get();
    if (settings != null) {
      emit(SettingsLoaded(settings));
    }
  }

  Future<void> _onUpdateLastUsedLocation(
    UpdateLastUsedLocation event,
    Emitter<SettingsState> emit,
  ) async {
    await _repo.updateLastUsedLocation(event.locationId);
    final settings = _repo.get();
    if (settings != null) {
      emit(SettingsLoaded(settings));
    }
  }

  Future<void> _onSwitchActiveIdentity(
    SwitchActiveIdentity event,
    Emitter<SettingsState> emit,
  ) async {
    await _repo.updateActiveIdentity(event.identity);
    final settings = _repo.get();
    if (settings != null) {
      emit(SettingsLoaded(settings));
    }
  }

  Future<void> _onUpdateIdentities(
    UpdateIdentities event,
    Emitter<SettingsState> emit,
  ) async {
    if (event.avatars != null) {
      await _repo.updateIdentitiesWithAvatars(event.identities, event.avatars!);
    } else {
      await _repo.updateIdentities(event.identities);
    }
    final settings = _repo.get();
    if (settings != null) {
      emit(SettingsLoaded(settings));
    }
  }

  Future<void> _onUpdateThemeColor(
    UpdateThemeColor event,
    Emitter<SettingsState> emit,
  ) async {
    await _repo.updateThemeColor(event.index);
    final settings = _repo.get();
    if (settings != null) {
      emit(SettingsLoaded(settings));
    }
  }

  Future<void> _onUpdateItemGridView(
    UpdateItemGridView event,
    Emitter<SettingsState> emit,
  ) async {
    await _repo.updateItemGridView(event.enabled);
    final settings = _repo.get();
    if (settings != null) emit(SettingsLoaded(settings));
  }
}
