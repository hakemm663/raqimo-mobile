import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every action in a top bar is an `RqIconChip`, so all bars share one look.
void main() {
  test('no plain IconButton in the actions of an RqAppBar', () {
    final List<String> plain = <String>[];
    for (final FileSystemEntity f in Directory('lib/features').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final String s = f.readAsStringSync();
      for (final Match m in RegExp(r'Rq(App|Brand)Bar\(').allMatches(s)) {
        int depth = 1;
        int i = m.end;
        while (depth > 0 && i < s.length) {
          if (s[i] == '(') depth++;
          if (s[i] == ')') depth--;
          i++;
        }
        if (RegExp(r'(?<!Rq)IconButton\(').hasMatch(s.substring(m.end, i))) plain.add(f.path);
      }
    }
    expect(plain, isEmpty);
  });
}
