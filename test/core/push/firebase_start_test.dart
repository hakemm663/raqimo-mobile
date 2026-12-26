import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The generated Firebase options cover iPhone only and throw on Android. Both
/// starts (app and background) must let Android use google-services.json.
void main() {
  test('Android never starts Firebase with the iPhone options', () {
    final String main = File('lib/main.dart').readAsStringSync();
    expect(main, matches(RegExp(r'TargetPlatform\.android\s*\?\s*null')));
    final String push = File('lib/core/push/push_service.dart').readAsStringSync();
    expect(push, contains('await Firebase.initializeApp();'));
  });
}
