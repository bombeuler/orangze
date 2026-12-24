import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:orangze/core/constants/hive_constants.dart';
import 'package:orangze/core/utils/storage_paths.dart';

void main() {
  late Directory tempDocs;

  setUp(() async {
    tempDocs = await Directory.systemTemp.createTemp('orangze_storage_test_');
  });

  tearDown(() async {
    if (await tempDocs.exists()) {
      await tempDocs.delete(recursive: true);
    }
  });

  test('mobile keeps documents root directory unchanged', () async {
    final resolved = await resolveAppStorageDirectory(
      documentsDirectoryProvider: () async => tempDocs,
      desktopOverride: false,
    );

    expect(resolved.path, tempDocs.path);
    expect(
      Directory(p.join(tempDocs.path, kDesktopStorageSubdir)).existsSync(),
      isFalse,
    );
  });

  test(
    'desktop uses orangze subdirectory and migrates legacy boxes and images',
    () async {
      final legacySpaces = File(p.join(tempDocs.path, '$kSpacesBox.hive'));
      await legacySpaces.writeAsString('legacy-spaces');
      final legacyLock = File(p.join(tempDocs.path, '$kSpacesBox.lock'));
      await legacyLock.writeAsString('');

      final legacyImgDir = Directory(p.join(tempDocs.path, kImageDirName));
      await legacyImgDir.create(recursive: true);
      final legacyPhoto = File(p.join(legacyImgDir.path, 'photo1.jpg'));
      await legacyPhoto.writeAsBytes([1, 2, 3]);

      final resolved = await prepareAppStorageDirectory(
        documentsDirectoryProvider: () async => tempDocs,
        desktopOverride: true,
      );

      expect(resolved.path, p.join(tempDocs.path, kDesktopStorageSubdir));
      expect(legacySpaces.existsSync(), isFalse);
      expect(legacyLock.existsSync(), isFalse);
      expect(legacyImgDir.existsSync(), isFalse);

      final migratedSpaces = File(p.join(resolved.path, '$kSpacesBox.hive'));
      expect(migratedSpaces.existsSync(), isTrue);
      expect(await migratedSpaces.readAsString(), 'legacy-spaces');

      final migratedPhoto = File(
        p.join(resolved.path, kImageDirName, 'photo1.jpg'),
      );
      expect(migratedPhoto.existsSync(), isTrue);
      expect(await migratedPhoto.readAsBytes(), [1, 2, 3]);

      final rewritten = rewriteLegacyDesktopImagePath(
        legacyPhoto.path,
        legacyImageDirPath: legacyImgDir.path,
        newImageDirPath: p.join(resolved.path, kImageDirName),
      );
      expect(rewritten, migratedPhoto.path);
    },
  );

  test('desktop migration does not overwrite newer target box files', () async {
    final targetDir = Directory(p.join(tempDocs.path, kDesktopStorageSubdir));
    await targetDir.create(recursive: true);
    final targetItems = File(p.join(targetDir.path, '$kItemsBox.hive'));
    await targetItems.writeAsString('newer-items');

    final legacyItems = File(p.join(tempDocs.path, '$kItemsBox.hive'));
    await legacyItems.writeAsString('older-items');

    await migrateLegacyDesktopStorage(tempDocs, targetDir);

    expect(await targetItems.readAsString(), 'newer-items');
    expect(legacyItems.existsSync(), isTrue);
  });
}
