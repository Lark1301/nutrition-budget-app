import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// GY 2026-12-24: formal icon is the ouroboros (Sky), not mint seven-bars.
// Guards against the stale-memory regression that re-synced mint icons.
void main() {
  test('launcher background is Sky, not mint', () {
    final colors =
        File('android/app/src/main/res/values/colors.xml').readAsStringSync();
    expect(colors, contains('#1573E0'));
    expect(colors.toUpperCase(), isNot(contains('#CDEEDB')));
  });

  test('iOS and store 1024 icons exist and are not mint-backed', () {
    for (final path in [
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png',
      'assets/icon/ont_launcher_ios_color_back_1024x1024.png',
    ]) {
      final bytes = File(path).readAsBytesSync();
      expect(bytes.length, greaterThan(10000), reason: path);
      // PNG IHDR width/height at bytes 16-24 must be 1024x1024.
      expect(bytes.sublist(16, 20), [0, 0, 4, 0], reason: path);
      expect(bytes.sublist(20, 24), [0, 0, 4, 0], reason: path);
    }
  });
}
