import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/utils/whatsapp.dart';

void main() {
  group('whatsAppUri', () {
    test('turns an Egyptian local mobile into international form', () {
      expect(whatsAppUri('hi', phone: '010 1234 5678').toString(), 'https://wa.me/201012345678?text=hi');
    });

    test('keeps an international number and strips symbols', () {
      expect(whatsAppUri('hi', phone: '+966 50 123 4567').path, '/966501234567');
    });

    test('opens the contact picker when there is no usable number', () {
      expect(whatsAppUri('hi', phone: null).path, '/');
      expect(whatsAppUri('hi', phone: '12').path, '/');
    });

    test('encodes the message', () {
      expect(whatsAppUri('a b&c').query, 'text=a%20b%26c');
    });
  });
}
