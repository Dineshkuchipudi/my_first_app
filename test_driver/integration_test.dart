import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

// Saves each screenshot the test takes into the screenshots/ folder.
Future<void> main() async {
  await integrationDriver(
    onScreenshot: (String name, List<int> image, [Map<String, Object?>? args]) async {
      final file = File('screenshots/$name.png');
      file.createSync(recursive: true);
      file.writeAsBytesSync(image);
      return true;
    },
  );
}
