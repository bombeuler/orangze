import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orangze/ui/profile/screens/profile_screen.dart';

void main() {
  testWidgets('shows identity initials when the avatar file is unavailable', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ProfileAvatar(
            identity: 'Saphira',
            avatarPath: '/missing/avatar.png',
          ),
        ),
      ),
    );

    expect(find.text('S'), findsOneWidget);
  });
}
