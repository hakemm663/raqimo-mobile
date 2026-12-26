import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Play Console says Raqimo uses no advertising ID, so the build must not ask for it.
void main() {
  test('the advertising ID permissions stay out of the app', () {
    final String manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    for (final String name in <String>[
      'com.google.android.gms.permission.AD_ID',
      'android.permission.ACCESS_ADSERVICES_AD_ID',
      'android.permission.ACCESS_ADSERVICES_ATTRIBUTION',
    ]) {
      expect(manifest, contains('"$name" tools:node="remove"'));
    }
  });
}
