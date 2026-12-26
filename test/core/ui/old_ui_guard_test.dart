import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The old look must not come back: no star background, floating bar, logo
/// headers or floating + anywhere in the app.
void main() {
  test('no file uses the removed UI', () {
    const List<String> removed = <String>[
      'SpaceBackground',
      'RaqimoBottomNavBar',
      'RaqimoHeader',
      'RaqimoAppBar',
      'BrandBarActions',
      'GradientFab',
      'FloatingActionButton(',
      'FloatingActionButton.extended(',
      'PlaceholderPage',
      'MorePage',
    ];
    final List<String> found = <String>[
      for (final FileSystemEntity f
          in Directory('lib').listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart'))
          for (final String name in removed)
            if (f.readAsStringSync().contains(name)) '${f.path}: $name',
    ];
    expect(found, isEmpty);
  });

  test('pages opened from a tab cover the bottom bar', () {
    final RegExp insideTab =
        RegExp(r'Navigator\.of\(context\)\s*\.push(Replacement)?\b');
    final List<String> found = <String>[
      for (final FileSystemEntity f
          in Directory('lib/features').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            insideTab.hasMatch(f.readAsStringSync()))
          f.path,
    ];
    expect(found, isEmpty,
        reason: 'use context.push or Navigator.of(context, rootNavigator: true)');
  });
}
