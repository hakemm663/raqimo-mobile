import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/business/domain/entities/business.dart';

void main() {
  BusinessSummary parse(Object? logo) => BusinessSummary.fromJson(
      <String, dynamic>{'id': 'b1', 'name': 'Demo', 'logo_url': logo});

  test('reads the logo the backend returns', () {
    expect(parse('https://example.com/l.png').logoUrl,
        'https://example.com/l.png');
  });

  test('an empty logo counts as no logo', () {
    expect(parse('').logoUrl, isNull);
    expect(parse(null).logoUrl, isNull);
  });
}
