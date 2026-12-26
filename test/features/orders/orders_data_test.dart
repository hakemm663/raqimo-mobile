import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/features/orders/data/datasources/orders_remote_data_source.dart';
import 'package:raqimo/features/orders/domain/entities/checkout_params.dart';
import 'package:raqimo/features/orders/domain/entities/create_order_params.dart';
import 'package:raqimo/features/orders/domain/entities/order.dart';

/// One order exactly as ORDER_SELECT returns it.
Map<String, dynamic> row(String status, {String id = 'o1', String at = '2026-12-20T10:00:00Z'}) => <String, dynamic>{
      'id': id,
      'order_number': 'ORD-7',
      'status': status,
      'channel': 'whatsapp',
      'currency_code': 'SAR',
      'total': '46.50',
      'notes': null,
      'invoice_id': null,
      'customer_id': 'c1',
      'created_at': at,
      'customer': <String, dynamic>{'id': 'c1', 'name': 'Sample customer', 'phone': '+100'},
      'items': <dynamic>[
        <String, dynamic>{
          'id': 'i1',
          'product_id': null,
          'description': 'Coffee beans',
          'quantity': 1.5,
          'unit_price': 31,
          'line_total': 46.5
        },
      ],
    };

class _Api implements BackendApiClient {
  final List<(String, Object?)> calls = <(String, Object?)>[];

  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async {
    calls.add((path, query));
    return <String, dynamic>{
      'data': <dynamic>[row('delivered')]
    };
  }

  @override
  Future<List<dynamic>> getAll(String path, {Map<String, String?>? query, int max = 2000}) async {
    calls.add((path, query));
    return switch (query?['status']) {
      'confirmed' => <dynamic>[row('confirmed', id: 'new', at: '2026-12-24T10:00:00Z')],
      'ready' => <dynamic>[row('ready', id: 'old', at: '2026-12-01T10:00:00Z')],
      _ => <dynamic>[],
    };
  }

  @override
  Future<dynamic> post(String path, {Object? body}) async {
    calls.add((path, body));
    return path.endsWith('/checkout')
        ? <String, dynamic>{
            'order': <String, dynamic>{...row('confirmed'), 'invoice_id': 'inv'},
            'receipt': <String, dynamic>{}
          }
        : row('confirmed');
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

void main() {
  late _Api api;
  late OrdersRemoteDataSource source;
  setUp(() => source = OrdersRemoteDataSource(api = _Api()));

  test("reads the server's own field names", () async {
    final CommerceOrder o = (await source.getOrders(OrdersView.delivered)).orders.single;
    expect(o.currency, 'SAR');
    expect(o.total, 46.5);
    expect(o.channel, OrderChannel.whatsapp);
    expect(o.customerPhone, '+100');
    expect(o.items.single.description, 'Coffee beans');
    expect(o.items.single.quantity, 1.5);
    expect(o.items.single.total, 46.5);
    expect(o.items.single.productId, isNull);
  });

  test('to prepare asks for each open status and puts the oldest first', () async {
    final List<CommerceOrder> orders = (await source.getOrders(OrdersView.toPrepare)).orders;
    expect(orders.map((CommerceOrder o) => o.id), <String>['old', 'new']);
    expect(api.calls.map(((String, Object?) c) => (c.$2! as Map<String, String?>)['status']),
        <String>['confirmed', 'fulfilling', 'ready']);
  });

  test('create sends only what the server accepts', () async {
    await source.createOrder(const CreateOrderParams(
      lines: <NewOrderLine>[NewOrderLine(productId: 'p', name: 'Tea', unitPrice: 5, quantity: 2)],
      currency: 'EGP',
      confirmNow: false,
    ));
    expect(api.calls.single.$2, <String, dynamic>{
      'items': <Map<String, dynamic>>[
        <String, dynamic>{'productId': 'p', 'description': 'Tea', 'quantity': 2, 'unitPrice': 5.0}
      ],
      'channel': 'manual',
      'status': 'draft',
      'currency': 'EGP',
    });
  });

  test('pay later never sends a payment, paid now sends the method', () async {
    expect((await source.checkout(const CheckoutParams.payLater('o1'))).invoiceId, 'inv');
    await source.checkout(const CheckoutParams.paidNow('o1', method: 'card'));
    expect(api.calls.map(((String, Object?) c) => c.$2), <Object?>[
      <String, dynamic>{'mode': 'sent'},
      <String, dynamic>{'mode': 'paid_now', 'paymentMethod': 'card'},
    ]);
  });

  test('a product is added once and never past its stock', () {
    const NewOrderLine tea = NewOrderLine(productId: 'p', name: 'Tea', unitPrice: 5, max: 2);
    List<NewOrderLine> lines = <NewOrderLine>[];
    for (int i = 0; i < 4; i++) {
      lines = addLine(lines, tea);
    }
    expect(lines.single.quantity, 2);
  });
}
