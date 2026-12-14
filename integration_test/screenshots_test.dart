// Opens VAB on an Android emulator, taps through it and takes screenshots.
// Run by .github/workflows/screenshots.yml (push to the "screenshots" branch).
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

// Waits (up to 20 seconds) until the constituency card has loaded from Supabase.
Future<void> waitForServer(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 500));
    if (find.byIcon(Icons.cloud_done).evaluate().isNotEmpty ||
        find.byIcon(Icons.cloud_off).evaluate().isNotEmpty) {
      return;
    }
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('VAB screenshots', (tester) async {
    // Start fresh, so the app opens in Telugu like a new install.
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    await app.main();
    await waitForServer(tester);
    await tester.pumpAndSettle();
    await binding.convertFlutterSurfaceToImage();
    await settle(tester);

    await binding.takeScreenshot('1-home-telugu');

    await tester.tap(find.byIcon(Icons.translate));
    await settle(tester);
    await binding.takeScreenshot('2-language-menu');

    await tester.tap(find.text('English'));
    await settle(tester);
    await binding.takeScreenshot('3-home-english');

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.text('हिंदी'));
    await settle(tester);
    await binding.takeScreenshot('4-home-hindi');

    // The card must show live data from Supabase, not the offline message.
    expect(find.byIcon(Icons.cloud_done), findsOneWidget);
  });
}
