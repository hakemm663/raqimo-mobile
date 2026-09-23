import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/api/api_response.dart';
import 'package:raqimo/core/api/backend_api_client.dart';

void main() {
  group('unwrapList', () {
    test('returns a bare array as-is', () {
      expect(unwrapList(<dynamic>[1, 2, 3]), <dynamic>[1, 2, 3]);
    });

    test('unwraps a { data: [...] } envelope', () {
      expect(
        unwrapList(<String, dynamic>{
          'data': <dynamic>[1, 2],
          'pagination': <String, dynamic>{},
        }),
        <dynamic>[1, 2],
      );
    });

    test('returns empty for a shape with no list', () {
      expect(unwrapList(<String, dynamic>{'data': 5}), <dynamic>[]);
      expect(unwrapList(null), <dynamic>[]);
    });
  });

  group('unwrapObject', () {
    test('returns a bare object as-is', () {
      expect(unwrapObject(<String, dynamic>{'id': 'a'}), <String, dynamic>{'id': 'a'});
    });

    test('unwraps a { data: {...} } envelope', () {
      expect(
        unwrapObject(<String, dynamic>{
          'data': <String, dynamic>{'id': 'b'},
        }),
        <String, dynamic>{'id': 'b'},
      );
    });

    test('throws a typed error on a non-object payload', () {
      expect(() => unwrapObject(<dynamic>[1, 2]), throwsA(isA<BackendApiException>()));
    });
  });
}
