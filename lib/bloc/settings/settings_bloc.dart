import 'package:bloc/bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/space_repository.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository _repo;
  final SpaceRepository _spaceRepo;

  SettingsBloc(this._repo, this._spaceRepo) : super(SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<UpdateThemeMode>(_onUpdateThemeMode);
    on<UpdateLocale>(_onUpdateLocale);
    on<UpdateLastUsedLocation>(_onUpdateLastUsedLocation);
    on<SwitchActiveIdentity>(_onSwitchActiveIdentity);
    on<UpdateIdentities>(_onUpdateIdentities);
    on<UpdateThemeColor>(_onUpdateThemeColor);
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
    await _repo.updateIdentities(event.identities);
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

      final spaceColor = AppTheme.seedColor(event.index).value;
      final defaultSpaceId = settings.defaultSpaceId;
      if (defaultSpaceId != null) {
        final space = _spaceRepo.getById(defaultSpaceId);
        if (space != null) {
          space.color = spaceColor;
          await _spaceRepo.save(space);
        }
      }
    }
  }
}
