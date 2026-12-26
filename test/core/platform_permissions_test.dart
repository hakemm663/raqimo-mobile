import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// iOS closes an app that asks for access without its reason text.
void main() {
  final String plist = File('ios/Runner/Info.plist').readAsStringSync();
  final String manifest =
      File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

  for (final String key in <String>[
    'NSCameraUsageDescription',
    'NSContactsUsageDescription',
    'NSLocationWhenInUseUsageDescription',
    'NSMicrophoneUsageDescription',
    'NSPhotoLibraryUsageDescription',
    'NSSpeechRecognitionUsageDescription',
  ]) {
    test('Info.plist explains $key', () => expect(plist, contains(key)));
  }

  test('no background location', () {
    expect(plist, isNot(contains('NSLocationAlways')));
    expect(manifest, isNot(contains('ACCESS_BACKGROUND_LOCATION')));
  });

  test('business data is not copied into Android backups', () {
    expect(manifest, contains('android:allowBackup="false"'));
  });
}
