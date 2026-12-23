import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:orangze/data/repositories/location_repository.dart';
import 'package:orangze/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('creates flat locations and an item on Android', (tester) async {
    final suffix = (DateTime.now().millisecondsSinceEpoch % 100000).toString();
    final spaceName = '测试空间$suffix';
    final firstLocationName = '测试位置一$suffix';
    final secondLocationName = '测试位置二$suffix';
    final itemName = '集成测试物品$suffix';
    final tagName = '测试标签$suffix';
    final categoryName = '测试分类$suffix';
    await app.main();
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('add_space_fab')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('add_space_fab')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('space_name_field')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('space_save_button')));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a space name').evaluate().isNotEmpty ||
          find.text('请输入空间名称').evaluate().isNotEmpty,
      isTrue,
    );

    await tester.enterText(
      find.byKey(const ValueKey('space_name_field')),
      spaceName,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('space_save_button')));
    await tester.pumpAndSettle();

    expect(find.text(spaceName), findsOneWidget);

    await tester.tap(find.text(spaceName));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('space_overflow_menu')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('space_manage_locations_menu_item')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add_location_fab')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('location_name_field')),
      firstLocationName,
    );
    await tester.tap(find.byKey(const ValueKey('location_save_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('add_location_fab')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('location_name_field')),
      secondLocationName,
    );
    await tester.tap(find.byKey(const ValueKey('location_save_button')));
    await tester.pumpAndSettle();

    final locations = LocationRepository().getAll();
    final first = locations.singleWhere(
      (location) => location.name == firstLocationName,
    );
    final second = locations.singleWhere(
      (location) => location.name == secondLocationName,
    );
    expect(first.parentId, isNull);
    expect(second.parentId, isNull);
    expect(find.text(secondLocationName), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('items_tab')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add_item_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('item_name_field')),
      itemName,
    );
    await tester.tap(find.byKey(const ValueKey('item_location_selector')));
    await tester.pumpAndSettle();
    expect(find.text(secondLocationName), findsOneWidget);
    await tester.tap(find.text(secondLocationName));
    await tester.pumpAndSettle();

    final addTagButton = find.byKey(const ValueKey('item_add_tag_button'));
    await tester.ensureVisible(addTagButton);
    await tester.tap(addTagButton);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('item_new_tag_name_field')),
      tagName,
    );
    await tester.tap(
      find.byKey(const ValueKey('item_create_tag_confirm_button')),
    );
    await tester.pumpAndSettle();
    expect(find.text(tagName), findsOneWidget);

    final categorySelector = find.byKey(
      const ValueKey('item_category_selector'),
    );
    await tester.ensureVisible(categorySelector);
    await tester.tap(categorySelector);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('item_create_category_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('item_new_category_name_field')),
      categoryName,
    );
    await tester.tap(
      find.byKey(const ValueKey('item_create_category_confirm_button')),
    );
    await tester.pumpAndSettle();
    expect(find.text(categoryName), findsOneWidget);

    final saveButton = find.byKey(const ValueKey('item_save_button'));
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text(itemName), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('item_filter_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('item_filter_tag_tile')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('item_filter_tag_tile')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(tagName).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('item_filter_apply_button')));
    await tester.pumpAndSettle();
    expect(find.text(itemName), findsOneWidget);

    await tester.tap(find.text(itemName));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home_tab')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('add_space_fab')), findsOneWidget);
    expect(find.text(itemName), findsNothing);

    await tester.tap(find.byKey(const ValueKey('items_tab')));
    await tester.pumpAndSettle();
    expect(find.text(itemName), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('add_item_fab')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('item_quantity_field')),
      '-1',
    );
    final invalidItemSaveButton = find.byKey(
      const ValueKey('item_save_button'),
    );
    await tester.ensureVisible(invalidItemSaveButton);
    await tester.tap(invalidItemSaveButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Enter an item name').evaluate().isNotEmpty ||
          find.text('请输入物品名称').evaluate().isNotEmpty,
      isTrue,
    );
    expect(
      find.text('Quantity must be 0 or more').evaluate().isNotEmpty ||
          find.text('数量不能为负数').evaluate().isNotEmpty,
      isTrue,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('suites_tab')));
    await tester.pumpAndSettle();
    expect(
      find.text('Daily Plan').evaluate().isNotEmpty ||
          find.text('每日安排').evaluate().isNotEmpty,
      isTrue,
    );
    await tester.tap(find.byKey(const ValueKey('profile_tab')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('identity_switcher')));
    await tester.pumpAndSettle();

    expect(
      find.text('Identities').evaluate().isNotEmpty ||
          find.text('身份管理').evaluate().isNotEmpty,
      isTrue,
    );
  });
}
