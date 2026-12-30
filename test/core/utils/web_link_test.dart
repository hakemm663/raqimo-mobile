import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/utils/web_link.dart';

void main() {
  test('a normal https address opens', () {
    expect(safeWebUri(' https://files.example.com/a.pdf?token=1 ')?.host, 'files.example.com');
  });

  test('anything else is refused', () {
    for (final String url in <String>[
      '',
      'http://example.com',
      'intent://scan/#Intent;scheme=zxing;end',
      'file:///data/data/com.raqimo.app/files/x',
      'javascript:alert(1)',
      'tel:+20100',
      'https://',
      'https://bank.com@other.example',
      'https://[bad',
      '/relative/path',
    ]) {
      expect(safeWebUri(url), isNull, reason: url);
    }
  });
}
