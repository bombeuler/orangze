import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:orangze/core/constants/hive_constants.dart';
import 'package:orangze/data/models/category.dart';
import 'package:orangze/data/models/item.dart';
import 'package:orangze/data/models/tag.dart';
import 'package:orangze/data/repositories/category_repository.dart';
import 'package:orangze/data/repositories/item_repository.dart';
import 'package:orangze/data/repositories/tag_repository.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'orangze_category_test_',
    );
    Hive.init(tempDirectory.path);
    if (!Hive.isAdapterRegistered(kCategoryTypeId)) {
      Hive.registerAdapter(CategoryAdapter());
    }
    if (!Hive.isAdapterRegistered(kItemTypeId)) {
      Hive.registerAdapter(ItemAdapter());
    }
    if (!Hive.isAdapterRegistered(kTagTypeId)) {
      Hive.registerAdapter(TagAdapter());
    }
    await Hive.openBox<Category>(kCategoriesBox);
    await Hive.openBox<Item>(kItemsBox);
    await Hive.openBox<Tag>(kTagsBox);
  });

  setUp(() async {
    await Hive.box<Category>(kCategoriesBox).clear();
    await Hive.box<Item>(kItemsBox).clear();
    await Hive.box<Tag>(kTagsBox).clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test(
    'deleting a category removes descendants and clears item references',
    () async {
      final categories = CategoryRepository();
      final items = ItemRepository();
      await categories.save(Category(id: 'parent', name: 'Parent'));
      await categories.save(
        Category(id: 'child', name: 'Child', parentId: 'parent'),
      );
      await categories.save(
        Category(id: 'grandchild', name: 'Grandchild', parentId: 'child'),
      );
      await items.save(
        Item(
          id: 'item',
          locationId: 'location',
          name: 'Item',
          categoryId: 'grandchild',
        ),
      );

      final deletedIds = await categories.delete('parent');
      await items.clearCategoryIds(deletedIds);

      expect(categories.getAll(), isEmpty);
      expect(items.getById('item')!.categoryId, isNull);
    },
  );

  test('removing a tag clears only that tag from item references', () async {
    final items = ItemRepository();
    await items.save(
      Item(
        id: 'item',
        locationId: 'location',
        name: 'Item',
        tags: ['remove', 'keep'],
      ),
    );

    await items.removeTagId('remove');

    expect(items.getById('item')!.tags, ['keep']);
  });

  test('creates a category and tag with persistent generated IDs', () async {
    final categories = CategoryRepository();
    final tags = TagRepository();

    final parent = await categories.create(name: ' Clothing ');
    final child = await categories.create(
      name: ' Shirts ',
      parentId: parent.id,
    );
    final tag = await tags.create(name: ' Seasonal ', color: 0xFF4CAF50);

    expect(parent.name, 'Clothing');
    expect(child.parentId, parent.id);
    expect(child.sortOrder, 1);
    expect(categories.getById(child.id)?.name, 'Shirts');
    expect(tags.getById(tag.id)?.name, 'Seasonal');
  });

  test('rejects an inline category with a missing parent', () async {
    final categories = CategoryRepository();

    await expectLater(
      categories.create(name: 'Child', parentId: 'missing'),
      throwsArgumentError,
    );
  });
}
