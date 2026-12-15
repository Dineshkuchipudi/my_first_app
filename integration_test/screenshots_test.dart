// Opens VAB on an Android emulator, taps through it and takes screenshots.
// Run by .github/workflows/screenshots.yml (push to the "screenshots" branch).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vab/greeting_screen.dart';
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

// Pumps frames for a while without waiting for animations to stop
// (the greeting's gold ring turns forever, so pumpAndSettle would never finish).
Future<void> pumpFor(WidgetTester tester, int milliseconds) async {
  for (var t = 0; t < milliseconds; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

// Test-only copy of the birthday greeting, so screenshots can be taken on any day
// without switching a greeting on in the real database.
const Map<String, dynamic> previewGreeting = {
  'person_te': 'శ్రీ వరికూటి అశోక్ బాబు గారికి',
  'person_en': 'Shri Varikuti Ashok Babu',
  'person_hi': 'श्री वरिकूटि अशोक बाबू जी को',
  'title_te': 'జన్మదిన శుభాకాంక్షలు',
  'title_en': 'Happy Birthday',
  'title_hi': 'जन्मदिन की हार्दिक शुभकामनाएं',
  'watermark_te': 'రెబల్ స్టార్',
  'watermark_en': 'REBEL STAR',
  'watermark_hi': 'रेबल स्टार',
  'image_asset': 'vab_birthday.jpg',
};

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('VAB screenshots', (tester) async {
    // Start fresh, so the app opens in Telugu like a new install.
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    await app.main();

    // If a greeting is live (birthday, festival), it opens on top of the home screen.
    var greetingShown = false;
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      if (find.byKey(const Key('greeting-screen')).evaluate().isNotEmpty) {
        greetingShown = true;
        break;
      }
    }
    await binding.convertFlutterSurfaceToImage();
    await tester.pump();

    if (greetingShown) {
      await pumpFor(tester, 1600);
      await binding.takeScreenshot('0-greeting-te');
      await tester.tap(find.byKey(const Key('greeting-continue')));
      await pumpFor(tester, 900);
    }

    await waitForServer(tester);
    await settle(tester);
    await binding.takeScreenshot('1-home-telugu');

    {
      final greeting = await loadActiveGreeting() ?? previewGreeting;
      for (final lang in ['te', 'en', 'hi']) {
        Navigator.of(tester.element(find.byType(app.HomeScreen))).push(
          MaterialPageRoute<void>(
            builder: (_) => GreetingScreen(greeting: greeting, language: lang),
          ),
        );
        await pumpFor(tester, 1800);
        await binding.takeScreenshot('0-preview-greeting-$lang');
        await tester.tap(find.byKey(const Key('greeting-continue')));
        await pumpFor(tester, 900);
      }
      await settle(tester);
    }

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
