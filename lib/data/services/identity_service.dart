import '../../core/utils/image_utils.dart';
import '../models/app_settings.dart';
import '../repositories/item_repository.dart';
import '../repositories/suite_repository.dart';
import '../repositories/daily_suite_plan_repository.dart';
import '../repositories/settings_repository.dart';

class IdentityService {
  IdentityService(
    this._settingsRepository,
    this._itemRepository,
    this._suiteRepository,
    this._dailySuitePlanRepository,
  );

  final SettingsRepository _settingsRepository;
  final ItemRepository _itemRepository;
  final SuiteRepository _suiteRepository;
  final DailySuitePlanRepository _dailySuitePlanRepository;

  AppSettings get settings => _settingsRepository.get()!;

  int itemCount(String identity) => _itemRepository.countByIdentity(identity);

  Future<void> create(String name, {String? avatarPath}) async {
    final normalized = _validateName(name);
    final current = settings;
    if (current.identities.contains(normalized)) {
      throw ArgumentError.value(
        name,
        'name',
        'An identity with this name exists',
      );
    }
    final originalNames = List<String>.from(current.identities);
    final originalAvatars = List<String?>.from(current.identityAvatars);
    final originalThemeColors = List<int>.from(
      current.identityThemeColorIndexes,
    );
    final originalItemGridViews = List<bool>.from(
      current.identityItemGridViews,
    );
    final names = [...originalNames, normalized];
    final avatars = [...originalAvatars, avatarPath];
    final themeColors = [
      ...originalThemeColors,
      current.themeColorIndexFor(current.activeIdentity),
    ];
    final itemGridViews = [...originalItemGridViews, false];
    try {
      await _settingsRepository.updateIdentitiesWithAvatarsAndThemeColors(
        names,
        avatars,
        themeColors,
        itemGridViews,
      );
      await _settingsRepository.updateActiveIdentity(normalized);
    } catch (_) {
      await _settingsRepository.updateIdentitiesWithAvatarsAndThemeColors(
        originalNames,
        originalAvatars,
        originalThemeColors,
        originalItemGridViews,
      );
      rethrow;
    }
  }

  Future<void> rename(
    String oldName,
    String newName, {
    String? avatarPath,
  }) async {
    final normalized = _validateName(newName);
    final current = settings;
    final index = current.identities.indexOf(oldName);
    if (index < 0) {
      throw ArgumentError.value(oldName, 'oldName', 'Unknown identity');
    }
    if (normalized != oldName && current.identities.contains(normalized)) {
      throw ArgumentError.value(
        newName,
        'newName',
        'An identity with this name exists',
      );
    }

    final oldAvatar = current.identityAvatars[index];
    final originalNames = List<String>.from(current.identities);
    final originalAvatars = List<String?>.from(current.identityAvatars);
    final originalThemeColors = List<int>.from(
      current.identityThemeColorIndexes,
    );
    final originalItemGridViews = List<bool>.from(
      current.identityItemGridViews,
    );
    final originalActiveIdentity = current.activeIdentity;
    final names = List<String>.from(current.identities)..[index] = normalized;
    final avatars = List<String?>.from(current.identityAvatars)
      ..[index] = avatarPath;
    final themeColors = List<int>.from(current.identityThemeColorIndexes);
    final itemGridViews = List<bool>.from(current.identityItemGridViews);
    final updatedItemIds = <String>[];
    try {
      updatedItemIds.addAll(
        await _itemRepository.replaceIdentity(oldName, normalized),
      );
      await _suiteRepository.replaceIdentity(oldName, normalized);
      await _dailySuitePlanRepository.replaceIdentity(oldName, normalized);
      await _settingsRepository.updateIdentitiesWithAvatarsAndThemeColors(
        names,
        avatars,
        themeColors,
        itemGridViews,
      );
      if (current.activeIdentity == oldName) {
        await _settingsRepository.updateActiveIdentity(normalized);
      }
    } catch (_) {
      await _itemRepository.setIdentityForItems(updatedItemIds, oldName);
      await _suiteRepository.replaceIdentity(normalized, oldName);
      await _dailySuitePlanRepository.replaceIdentity(normalized, oldName);
      await _settingsRepository.updateIdentitiesWithAvatarsAndThemeColors(
        originalNames,
        originalAvatars,
        originalThemeColors,
        originalItemGridViews,
      );
      await _settingsRepository.updateActiveIdentity(originalActiveIdentity);
      rethrow;
    }
    if (oldAvatar != null && oldAvatar != avatarPath) {
      await deleteImageFile(oldAvatar);
    }
  }

  Future<void> delete(String name, String targetIdentity) async {
    final current = settings;
    final index = current.identities.indexOf(name);
    if (index < 0) throw ArgumentError.value(name, 'name', 'Unknown identity');
    if (current.identities.length <= 1) {
      throw StateError('The last identity cannot be deleted');
    }
    if (name == targetIdentity ||
        !current.identities.contains(targetIdentity)) {
      throw ArgumentError.value(
        targetIdentity,
        'targetIdentity',
        'Invalid target identity',
      );
    }

    final avatar = current.identityAvatars[index];
    final originalNames = List<String>.from(current.identities);
    final originalAvatars = List<String?>.from(current.identityAvatars);
    final originalThemeColors = List<int>.from(
      current.identityThemeColorIndexes,
    );
    final originalItemGridViews = List<bool>.from(
      current.identityItemGridViews,
    );
    final originalActiveIdentity = current.activeIdentity;
    final names = List<String>.from(current.identities)..removeAt(index);
    final avatars = List<String?>.from(current.identityAvatars)
      ..removeAt(index);
    final themeColors = List<int>.from(current.identityThemeColorIndexes)
      ..removeAt(index);
    final itemGridViews = List<bool>.from(current.identityItemGridViews)
      ..removeAt(index);
    final updatedItemIds = <String>[];
    try {
      updatedItemIds.addAll(
        await _itemRepository.replaceIdentity(name, targetIdentity),
      );
      await _suiteRepository.replaceIdentity(name, targetIdentity);
      await _dailySuitePlanRepository.replaceIdentity(name, targetIdentity);
      await _settingsRepository.updateIdentitiesWithAvatarsAndThemeColors(
        names,
        avatars,
        themeColors,
        itemGridViews,
      );
      if (current.activeIdentity == name) {
        await _settingsRepository.updateActiveIdentity(targetIdentity);
      }
    } catch (_) {
      await _itemRepository.setIdentityForItems(updatedItemIds, name);
      await _suiteRepository.replaceIdentity(targetIdentity, name);
      await _dailySuitePlanRepository.replaceIdentity(targetIdentity, name);
      await _settingsRepository.updateIdentitiesWithAvatarsAndThemeColors(
        originalNames,
        originalAvatars,
        originalThemeColors,
        originalItemGridViews,
      );
      await _settingsRepository.updateActiveIdentity(originalActiveIdentity);
      rethrow;
    }
    if (avatar != null && !avatars.contains(avatar)) {
      await deleteImageFile(avatar);
    }
  }

  String _validateName(String name) {
    final normalized = name.trim();
    if (normalized.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Identity name is required');
    }
    return normalized;
  }
}
