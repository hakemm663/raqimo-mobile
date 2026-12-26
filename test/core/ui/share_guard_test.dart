import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// iOS 26 opens nothing when a share has no origin, and no test on a Mac can
/// show that.
void main() {
  test('every share says where it comes from', () {
    final List<String> missing = <String>[
      for (final File f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart'))
          for (final Match m in RegExp(r'Share\.share\w*\(').allMatches(f.readAsStringSync()))
            if (!f.readAsStringSync().substring(m.start).split(');').first.contains('sharePositionOrigin') &&
                !f.readAsStringSync().substring(m.start).split(';').first.contains('sharePositionOrigin'))
              f.path,
    ];
    expect(missing, isEmpty);
  });
}
