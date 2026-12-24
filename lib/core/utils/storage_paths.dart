import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../constants/hive_constants.dart';

const String kDesktopStorageSubdir = 'orangze';

const List<String> kAllHiveBoxNames = [
  kSpacesBox,
  kLocationsBox,
  kItemsBox,
  kItemImagesBox,
  kTagsBox,
  kSuitesBox,
  kRemindersBox,
  kSettingsBox,
  kCategoriesBox,
  kDailySuitePlansBox,
];

bool get isDesktopPlatform =>
    !kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS);

/// Returns the root directory for Orangze's Hive boxes and image storage
/// without performing any legacy-file migration side effects.
///
/// Mobile platforms already sandbox [getApplicationDocumentsDirectory], so
/// their path is left untouched. Desktop platforms store everything inside a
/// dedicated `<Documents>/orangze/` subdirectory.
Future<Directory> resolveAppStorageDirectory({
  Future<Directory> Function()? documentsDirectoryProvider,
  bool? desktopOverride,
}) async {
  final docsDir =
      await (documentsDirectoryProvider ?? getApplicationDocumentsDirectory)();
  final useSubdir = desktopOverride ?? isDesktopPlatform;
  if (!useSubdir) {
    return docsDir;
  }
  final targetDir = Directory(p.join(docsDir.path, kDesktopStorageSubdir));
  if (!await targetDir.exists()) {
    await targetDir.create(recursive: true);
  }
  return targetDir;
}

/// Resolves the storage directory at app startup and migrates any legacy
/// desktop files previously written directly into `<Documents>/`.
///
/// Must only be called before opening Hive boxes.
Future<Directory> prepareAppStorageDirectory({
  Future<Directory> Function()? documentsDirectoryProvider,
  bool? desktopOverride,
}) async {
  final docsDir =
      await (documentsDirectoryProvider ?? getApplicationDocumentsDirectory)();
  final useSubdir = desktopOverride ?? isDesktopPlatform;
  if (!useSubdir) {
    return docsDir;
  }
  final targetDir = Directory(p.join(docsDir.path, kDesktopStorageSubdir));
  if (!await targetDir.exists()) {
    await targetDir.create(recursive: true);
  }
  await migrateLegacyDesktopStorage(docsDir, targetDir);
  return targetDir;
}

Future<void> migrateLegacyDesktopStorage(
  Directory legacyRoot,
  Directory targetDir,
) async {
  if (p.equals(legacyRoot.path, targetDir.path)) return;

  for (final boxName in kAllHiveBoxNames) {
    await _moveFileIfMissing(
      File(p.join(legacyRoot.path, '$boxName.hive')),
      File(p.join(targetDir.path, '$boxName.hive')),
    );
    final legacyLock = File(p.join(legacyRoot.path, '$boxName.lock'));
    if (await legacyLock.exists()) {
      final targetLock = File(p.join(targetDir.path, '$boxName.lock'));
      if (!await targetLock.exists()) {
        await _moveFileIfMissing(legacyLock, targetLock);
      } else {
        await legacyLock.delete();
      }
    }
  }

  final legacyImagesDir = Directory(p.join(legacyRoot.path, kImageDirName));
  if (await legacyImagesDir.exists()) {
    final targetImagesDir = Directory(p.join(targetDir.path, kImageDirName));
    if (!await targetImagesDir.exists()) {
      await targetImagesDir.create(recursive: true);
    }
    await for (final entity in legacyImagesDir.list()) {
      if (entity is! File) continue;
      final targetFile = File(
        p.join(targetImagesDir.path, p.basename(entity.path)),
      );
      await _moveFileIfMissing(entity, targetFile);
    }
    if (await legacyImagesDir.list().isEmpty) {
      await legacyImagesDir.delete();
    }
  }
}

/// Rewrites an image path from a legacy desktop `<Documents>/orangze_images/`
/// location to `<Documents>/orangze/orangze_images/` when the migrated file
/// exists at the new path.
String? rewriteLegacyDesktopImagePath(
  String? currentPath, {
  required String legacyImageDirPath,
  required String newImageDirPath,
}) {
  if (currentPath == null || currentPath.isEmpty) return currentPath;
  if (!p.isWithin(legacyImageDirPath, currentPath)) return currentPath;
  final relative = p.relative(currentPath, from: legacyImageDirPath);
  final candidate = p.join(newImageDirPath, relative);
  if (File(candidate).existsSync()) {
    return candidate;
  }
  return currentPath;
}

Future<void> _moveFileIfMissing(File source, File target) async {
  if (!await source.exists() || await target.exists()) return;
  try {
    await source.rename(target.path);
  } on FileSystemException {
    await source.copy(target.path);
    await source.delete();
  }
}
