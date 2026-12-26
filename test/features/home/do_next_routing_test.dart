import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/home/presentation/widgets/do_next_routing.dart';

void main() {
  group('doNextRoute — one case per backend destination', () {
    test('invoices → /invoices', () => expect(doNextRoute('invoices'), '/invoices'));
    test('tasks → /tasks', () => expect(doNextRoute('tasks'), '/tasks'));
    test('projects → /projects', () => expect(doNextRoute('projects'), '/projects'));
    test('attendance → /attendance', () => expect(doNextRoute('attendance'), '/attendance'));
    test('products → /products', () => expect(doNextRoute('products'), '/products'));
    // No screen yet — the row must be hidden, never a dead tap.
    test('crm → deals', () => expect(doNextRoute('crm'), '/deals'));
    test('followups → follow-ups', () => expect(doNextRoute('followups'), '/follow-ups'));
    test('leads → leads', () => expect(doNextRoute('leads'), '/leads'));
    test('orders → /orders', () => expect(doNextRoute('orders'), '/orders'));
    test('unknown / null → null', () {
      expect(doNextRoute(null), isNull);
      expect(doNextRoute('something-else'), isNull);
    });
  });

  group('doNextLocation — carries the backend filter', () {
    test('no params → bare route', () => expect(doNextLocation('invoices'), '/invoices'));
    test('params become a stable sorted query', () {
      expect(doNextLocation('invoices', <String, dynamic>{'status': 'overdue', 'customer': 'c1'}),
          '/invoices?customer=c1&status=overdue');
    });
    test('no page → null even with params', () {
      expect(doNextLocation('budgets', <String, dynamic>{'status': 'new'}), isNull);
    });
  });
}
