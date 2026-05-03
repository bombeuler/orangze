import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:orangze/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Core Flow Tests', () {
    testWidgets('app launches and shows default space', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      expect(find.text('空间'), findsOneWidget);
      expect(find.text('默认空间'), findsOneWidget);
    });

    testWidgets('add new space via FAB', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('add_space_fab')));
      await tester.pumpAndSettle();

      expect(find.text('添加空间'), findsOneWidget);
      expect(find.text('空间名称'), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('space_name_field')), '测试空间');
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('space_save_button')));
      await tester.pumpAndSettle();

      expect(find.text('测试空间'), findsOneWidget);
    });

    testWidgets('navigate tabs and switch identity', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.text('物品'));
      await tester.pumpAndSettle();
      expect(find.text('物品'), findsOneWidget);

      await tester.tap(find.text('我的'));
      await tester.pumpAndSettle();
      expect(find.text('标签管理'), findsOneWidget);

      await tester.tap(find.text('首页'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('identity_switcher')));
      await tester.pumpAndSettle();

      expect(find.text('身份管理'), findsOneWidget);
      expect(find.text('我'), findsWidgets);
    });
  });
}
