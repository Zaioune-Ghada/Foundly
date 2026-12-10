import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foundly/features/auth/screens/onboarding_screen.dart';

void main() {
  testWidgets('splash logo is horizontally centered', (tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(home: SplashScreen()),
    );

    final logo = tester.getRect(find.byType(Image));
    expect(logo.center.dx, closeTo(400, 0.5));

    // Unmount first so the splash timer does not try to navigate.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
