import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/push/push_service.dart';

void main() {
  group('PushService.routeForPayload', () {
    test('routes to /invoice/:id when an invoiceId is present', () {
      expect(
        PushService.routeForPayload(invoiceId: 'abc-123'),
        '/invoice/abc-123',
      );
    });

    test('routes to /notifications when invoiceId is null', () {
      expect(PushService.routeForPayload(), '/notifications');
    });

    test('routes to /notifications when invoiceId is an empty string', () {
      expect(PushService.routeForPayload(invoiceId: ''), '/notifications');
    });

    test('invoice route preserves the full UUID-style id', () {
      const String id = 'f47ac10b-58cc-4372-a567-0e02b2c3d479';
      expect(PushService.routeForPayload(invoiceId: id), '/invoice/$id');
    });

    test('invoice route is different for each distinct invoiceId', () {
      final String r1 = PushService.routeForPayload(invoiceId: 'id-1');
      final String r2 = PushService.routeForPayload(invoiceId: 'id-2');
      expect(r1, isNot(r2));
    });
  });
}
