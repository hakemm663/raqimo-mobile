import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The layers of CLAUDE.md, checked on every file: presentation -> domain -> data.
/// A cubit gets use cases, never a repository or the service locator, and no file
/// is left behind that the app cannot reach.
void main() {
  final Map<String, String> sources = <String, String>{
    for (final FileSystemEntity f in Directory('lib').listSync(recursive: true))
      if (f is File && f.path.endsWith('.dart') && !f.path.contains('/l10n/')) f.path: f.readAsStringSync(),
  };
  final RegExp directive = RegExp(r"^(?:import|export|part)\s+'([^']+)'", multiLine: true);

  /// The imports of [path]; files of this app as `lib/...`.
  List<String> importsOf(String path) => <String>[
        for (final RegExpMatch m in directive.allMatches(sources[path]!))
          if (m[1]!.startsWith('package:raqimo/'))
            m[1]!.replaceFirst('package:raqimo/', 'lib/')
          else if (m[1]!.contains(':'))
            m[1]!
          else
            Uri.parse(path).resolve(m[1]!).path,
      ];

  List<String> broken(bool Function(String path) inLayer, bool Function(String import) forbidden) => <String>[
        for (final String path in sources.keys.where(inLayer))
          for (final String import in importsOf(path).where(forbidden)) '$path imports $import',
      ];

  test('domain knows neither Flutter, data nor screens', () {
    expect(
      broken(
        (String p) => p.contains('/domain/'),
        (String i) =>
            i.startsWith('package:flutter/') || i == 'dart:ui' || i.contains('/data/') || i.contains('/presentation/'),
      ),
      isEmpty,
    );
  });

  test('data does not know the screens', () {
    expect(broken((String p) => p.contains('/data/'), (String i) => i.contains('/presentation/')), isEmpty);
  });

  test('screens and cubits never reach into data', () {
    expect(
      broken((String p) => p.startsWith('lib/features/') && p.contains('/presentation/'),
          (String i) => i.contains('/data/')),
      isEmpty,
    );
  });

  test('cubits receive use cases, not repositories or getIt', () {
    final RegExp wrong = RegExp(r'getIt[<(]|final \w*(?:Repository|DataSource)\b');
    expect(
      sources.entries
          .where((MapEntry<String, String> e) => e.key.contains('/presentation/cubit/') && wrong.hasMatch(e.value))
          .map((MapEntry<String, String> e) => e.key),
      isEmpty,
    );
  });

  test('every file is used by the app', () {
    final Set<String> seen = <String>{};
    final List<String> open = <String>['lib/main.dart'];
    while (open.isNotEmpty) {
      final String path = open.removeLast();
      if (sources.containsKey(path) && seen.add(path)) open.addAll(importsOf(path));
    }
    // Written by `flutterfire configure`, or by CI, and not in git.
    expect(sources.keys.toSet().difference(seen)..remove('lib/firebase_options.dart'), isEmpty);
  });
}
