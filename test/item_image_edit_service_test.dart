import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:orangze/core/constants/hive_constants.dart';
import 'package:orangze/data/models/item_image.dart';
import 'package:orangze/data/repositories/item_image_repository.dart';
import 'package:orangze/data/services/item_image_edit_service.dart';

void main() {
  late Directory tempDirectory;
  late ItemImageEditService service;
  late ItemImageRepository repository;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'orangze_image_edit_test_',
    );
    Hive.init(tempDirectory.path);
    Hive.registerAdapter(ItemImageAdapter());
    await Hive.openBox<ItemImage>(kItemImagesBox);
    repository = ItemImageRepository();
    service = ItemImageEditService(repository);
  });

  setUp(() async {
    await Hive.box<ItemImage>(kItemImagesBox).clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test(
    'discarding a draft leaves original images and removes only new files',
    () async {
      final original = File('${tempDirectory.path}/original.jpg');
      final added = File('${tempDirectory.path}/added.jpg');
      await original.writeAsBytes([1]);
      await added.writeAsBytes([2]);
      await repository.save(
        ItemImage(id: 'original', itemId: 'item', filePath: original.path),
      );

      await service.discardNewPaths(
        [original.path],
        [original.path, added.path],
      );

      expect(await original.exists(), isTrue);
      expect(await added.exists(), isFalse);
      expect(repository.getByItemId('item').single.filePath, original.path);
    },
  );

  test(
    'committing drafts persists final order and removes deselected originals',
    () async {
      final first = File('${tempDirectory.path}/first.jpg');
      final second = File('${tempDirectory.path}/second.jpg');
      final added = File('${tempDirectory.path}/added.jpg');
      await first.writeAsBytes([1]);
      await second.writeAsBytes([2]);
      await added.writeAsBytes([3]);
      await repository.save(
        ItemImage(
          id: 'first',
          itemId: 'item',
          filePath: first.path,
          sortOrder: 0,
        ),
      );
      await repository.save(
        ItemImage(
          id: 'second',
          itemId: 'item',
          filePath: second.path,
          sortOrder: 1,
        ),
      );

      await service.commit(
        itemId: 'item',
        originalPaths: [first.path, second.path],
        draftPaths: [added.path, first.path],
      );

      final images = repository.getByItemId('item');
      expect(images.map((image) => image.filePath), [added.path, first.path]);
      expect(images.map((image) => image.sortOrder), [0, 1]);
      expect(await second.exists(), isFalse);
      expect(await added.exists(), isTrue);
    },
  );
}
