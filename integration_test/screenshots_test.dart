// Opens VAB on an Android emulator, taps through it and takes screenshots.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vab/main.dart' as app;

// Draws extra frames so the test's tap markers fade before a screenshot.
Future<void> settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  for (var i = 0; i < 60; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('VAB screenshots', (tester) async {
    // Start fresh, so the app opens in Telugu like a new install.
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    await app.main();
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();

    await binding.takeScreenshot('1-home-telugu');

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await settle(tester);
    await binding.takeScreenshot('2-language-menu');

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await settle(tester);
    await binding.takeScreenshot('3-home-english');

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.text('हिंदी'));
    await tester.pumpAndSettle();
    await settle(tester);
    await binding.takeScreenshot('4-home-hindi');

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.text('తెలుగు'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('వీడియోలు'));
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await binding.takeScreenshot('5-coming-soon');
  });
}
