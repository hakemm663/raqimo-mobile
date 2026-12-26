import '../../domain/entities/order.dart';

double _num(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;

/// Reads an order as the server sends it: the `orders` row with its customer
/// and `order_items`.
CommerceOrder orderFromJson(Map<String, dynamic> j) {
  final Map<dynamic, dynamic>? customer = j['customer'] as Map<dynamic, dynamic>?;
  return CommerceOrder(
    id: j['id'] as String,
    orderNumber: j['order_number'] as String? ?? '',
    status: OrderStatus.values.asNameMap()[j['status']] ?? OrderStatus.confirmed,
    channel: OrderChannel.values.asNameMap()[j['channel']] ?? OrderChannel.manual,
    customerId: j['customer_id'] as String?,
    customerName: customer?['name'] as String?,
    customerPhone: customer?['phone'] as String?,
    invoiceId: j['invoice_id'] as String?,
    total: _num(j['total']),
    currency: j['currency_code'] as String? ?? 'EGP',
    notes: j['notes'] as String?,
    items: <OrderItem>[
      for (final Map<dynamic, dynamic> i
          in (j['items'] as List<dynamic>? ?? const <dynamic>[]).cast<Map<dynamic, dynamic>>())
        OrderItem(
          productId: i['product_id'] as String?,
          description: i['description'] as String? ?? '',
          quantity: _num(i['quantity']),
          unitPrice: _num(i['unit_price']),
          total: _num(i['line_total']),
        ),
    ],
    createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
  );
}
