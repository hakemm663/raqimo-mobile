import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Security rules of the app that a later change could break without anybody noticing.
void main() {
  final Map<String, String> code = <String, String>{
    for (final File f in Directory('lib').listSync(recursive: true).whereType<File>())
      if (f.path.endsWith('.dart') && !f.path.startsWith('lib/l10n/')) f.path: f.readAsStringSync(),
  };

  void nowhere(String rule, RegExp pattern, {Set<String> except = const <String>{}}) {
    test(rule, () {
      final List<String> found = <String>[
        for (final MapEntry<String, String> e in code.entries)
          if (!except.contains(e.key) && pattern.hasMatch(e.value)) e.key,
      ];
      expect(found, isEmpty);
    });
  }

  nowhere('an address from outside opens only through openWebLink',
      RegExp(r'launchUrl(String)?\(\s*Uri\.(parse|tryParse)|launchUrlString\('));
  nowhere('the certificate check is never switched off', RegExp('badCertificateCallback|allowBadCertificates'));
  nowhere('no web page runs inside the app', RegExp('WebViewController|InAppWebView'));
  nowhere('nothing is printed in a store build', RegExp(r'(?<![\w.])print\('));
  nowhere('the session is never kept in plain settings', RegExp(r'SharedPreferencesLocalStorage\('));

  test('Android: no backup, no plain http', () {
    final String manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:allowBackup="false"'));
    expect(manifest, contains('android:usesCleartextTraffic="false"'));
    expect(manifest, isNot(contains('android:debuggable')));
  });

  test('iPhone: plain http stays blocked and the files stay private', () {
    final String plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist, isNot(contains('NSAllowsArbitraryLoads')));
    expect(plist, isNot(contains('UIFileSharingEnabled')));
  });

  test('the app switcher does not show business data', () {
    expect(File('android/app/src/main/kotlin/com/raqimo/app/MainActivity.kt').readAsStringSync(),
        contains('setRecentsScreenshotEnabled(false)'));
    expect(File('ios/Runner/SceneDelegate.swift').readAsStringSync(), contains('sceneDidEnterBackground'));
  });
}
