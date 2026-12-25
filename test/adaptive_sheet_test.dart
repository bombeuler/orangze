import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orangze/ui/common/widgets/adaptive_sheet.dart';

void main() {
  Widget buildHarness({
    required Size size,
    required void Function(String? result) onResult,
    String? title = '选择位置',
    bool showDesktopCloseButton = true,
  }) {
    return MediaQuery(
      data: MediaQueryData(size: size),
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () async {
                  final result = await showAdaptiveSheet<String>(
                    context: context,
                    title: title,
                    showDesktopCloseButton: showDesktopCloseButton,
                    builder: (sheetContext) => ListView(
                      shrinkWrap: true,
                      children: [
                        ListTile(
                          title: const Text('桌面抽屉'),
                          onTap: () => Navigator.pop(sheetContext, 'loc-1'),
                        ),
                      ],
                    ),
                  );
                  onResult(result);
                },
                child: const Text('打开'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('compact viewport (<680) uses BottomSheet and returns value', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    String? received;
    await tester.pumpWidget(
      buildHarness(
        size: const Size(390, 844),
        onResult: (value) => received = value,
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byKey(const ValueKey('adaptive_sheet_dialog')), findsNothing);

    await tester.tap(find.text('桌面抽屉'));
    await tester.pumpAndSettle();

    expect(received, 'loc-1');
  });

  testWidgets('wide viewport (>=680) uses centered Dialog and returns value', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    String? received;
    await tester.pumpWidget(
      buildHarness(
        size: const Size(1280, 720),
        onResult: (value) => received = value,
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();

    final dialogFinder = find.byKey(const ValueKey('adaptive_sheet_dialog'));
    expect(dialogFinder, findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('选择位置'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('adaptive_sheet_close_button')),
      findsOneWidget,
    );

    final contentRect = tester.getRect(
      find.byKey(const ValueKey('adaptive_sheet_content')),
    );
    expect(contentRect.width, lessThanOrEqualTo(540.0));

    await tester.tap(find.text('桌面抽屉'));
    await tester.pumpAndSettle();

    expect(received, 'loc-1');
  });

  testWidgets('wide viewport Dialog closes via close button with null result', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    var called = false;
    String? received = 'initial';
    await tester.pumpWidget(
      buildHarness(
        size: const Size(1280, 720),
        onResult: (value) {
          called = true;
          received = value;
        },
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('adaptive_sheet_close_button')));
    await tester.pumpAndSettle();

    expect(called, isTrue);
    expect(received, isNull);
    expect(find.byKey(const ValueKey('adaptive_sheet_dialog')), findsNothing);
  });
}
