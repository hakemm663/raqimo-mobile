import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/checkout_params.dart';
import '../../domain/entities/create_order_params.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/orders_repository.dart';
import '../models/order_model.dart';

class OrdersRemoteDataSource {
  const OrdersRemoteDataSource(this._client);
  final BackendApiClient _client;

  static const String _path = '/commerce/orders';
  static const int _page = 100;

  static List<CommerceOrder> _orders(List<dynamic> rows) => <CommerceOrder>[
        for (final dynamic r in rows) orderFromJson((r as Map<dynamic, dynamic>).cast<String, dynamic>())
      ];

  Future<OrderBatch> getOrders(OrdersView view, {int offset = 0}) async {
    if (view.isPaged) {
      return _onePage(<String, String?>{
        if (view.statuses.isNotEmpty) 'status': view.statuses.single.name,
        if (offset > 0) 'offset': '$offset',
      });
    }
    final List<dynamic> rows = await _client
        .getAll(_path, query: <String, String?>{'status': view.statuses.map((OrderStatus s) => s.name).join(',')});
    // Oldest first: that customer has waited longest.
    final List<CommerceOrder> orders = _orders(rows)
      ..sort((CommerceOrder a, CommerceOrder b) => a.createdAt.compareTo(b.createdAt));
    return (orders: orders, hasMore: false);
  }

  Future<OrderBatch> searchOrders(String text) => _onePage(<String, String?>{'search': text});

  Future<OrderBatch> _onePage(Map<String, String?> query) async {
    final List<dynamic> rows =
        unwrapList(await _client.get(_path, query: <String, String?>{...query, 'limit': '$_page'}));
    return (orders: _orders(rows), hasMore: rows.length == _page);
  }

  Future<CommerceOrder> getOrder(String id) async => orderFromJson(unwrapObject(await _client.get('$_path/$id')));

  Future<CommerceOrder> createOrder(CreateOrderParams p, {required String clientKey}) async =>
      orderFromJson(unwrapObject(await _client.post(_path, body: <String, dynamic>{
        'clientKey': clientKey,
        'items': <Map<String, dynamic>>[
          for (final NewOrderLine l in p.lines)
            <String, dynamic>{
              if (l.productId != null) 'productId': l.productId,
              'description': l.name,
              'quantity': l.quantity,
              'unitPrice': l.unitPrice
            },
        ],
        if (p.customerId != null) 'customerId': p.customerId,
        'channel': p.channel.name,
        'status': p.confirmNow ? 'confirmed' : 'draft',
        'currency': p.currency,
        if (p.notes.trim().isNotEmpty) 'notes': p.notes.trim(),
      })));

  Future<CommerceOrder> changeStatus(String id, OrderStatus status) async => orderFromJson(
      unwrapObject(await _client.post('$_path/$id/status', body: <String, dynamic>{'status': status.name})));

  Future<CommerceOrder> checkout(CheckoutParams p) async {
    final Map<String, dynamic> r =
        unwrapObject(await _client.post('$_path/${p.orderId}/checkout', body: <String, dynamic>{
      'mode': p.paymentMethod == null ? 'sent' : 'paid_now',
      if (p.paymentMethod != null) 'paymentMethod': p.paymentMethod,
    }));
    return orderFromJson((r['order'] as Map<dynamic, dynamic>).cast<String, dynamic>());
  }
}
