import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The server refuses a list `limit` above 100 with a 400, which left the Tasks
/// page on an error. Longer lists use `BackendApiClient.getAll`.
void main() {
  test('no request asks for more than 100 rows', () {
    final RegExp limit = RegExp(r"'limit': '(\d+)'");
    final List<String> tooMany = <String>[
      for (final FileSystemEntity f in Directory('lib').listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart'))
          for (final RegExpMatch m in limit.allMatches(f.readAsStringSync()))
            if (int.parse(m[1]!) > 100) '${f.path}: ${m[1]}',
    ];
    expect(tooMany, isEmpty);
  });
}
