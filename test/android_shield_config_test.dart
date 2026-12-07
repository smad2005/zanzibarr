import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Impeller compatibility fallback is scoped to NVIDIA Shield', () {
    final activity = File(
      'android/app/src/main/kotlin/com/zanzibarr/zanzibarr/MainActivity.kt',
    ).readAsStringSync();

    expect(activity, contains('super.getFlutterShellArgs().apply'));
    expect(
      activity,
      contains('Build.MANUFACTURER.equals("NVIDIA", ignoreCase = true)'),
    );
    expect(
      activity,
      contains('Build.MODEL.contains("SHIELD", ignoreCase = true)'),
    );
    expect(activity, contains('remove(FlutterShellArgs.ARG_ENABLE_IMPELLER)'));
    expect(activity, contains('add(FlutterShellArgs.ARG_DISABLE_IMPELLER)'));

    // Do not disable Impeller globally on every Android device.
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(
      manifest,
      isNot(contains('io.flutter.embedding.android.EnableImpeller')),
    );
  });
}
