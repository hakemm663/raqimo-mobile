import '../../domain/entities/sale_receipt.dart';

double _d(Object? v) => (v as num?)?.toDouble() ?? 0;

/// pos_receipt. A receipt without a total is an error, never 0.
SaleReceipt saleReceiptFromJson(Map<String, dynamic> j) {
  if (j['total'] == null) throw const FormatException('pos_receipt missing total');
  final Map<dynamic, dynamic> shop = j['business'] as Map<dynamic, dynamic>? ?? const <dynamic, dynamic>{};
  return SaleReceipt(
    shopName: shop['name'] as String?,
    shopNameAr: shop['nameAr'] as String?,
    shopAddress: shop['address'] as String?,
    shopPhone: shop['phone'] as String?,
    taxNumber: shop['taxNumber'] as String?,
    orderNumber: j['orderNumber'] as String?,
    invoiceNumber: j['invoiceNumber'] as String?,
    invoiceId: j['invoiceId'] as String?,
    issuedAt: DateTime.tryParse(j['issuedAt'] as String? ?? '')?.toLocal() ?? DateTime.now(),
    currency: j['currency'] as String? ?? 'EGP',
    subtotal: _d(j['subtotal']),
    discount: _d(j['discount']),
    vatRate: _d(j['vatRate']),
    vatMixed: j['vatMixed'] == true,
    vat: _d(j['vatAmount']),
    total: _d(j['total']),
    payments: <({String method, double amount})>[
      for (final Map<dynamic, dynamic> p
          in (j['payments'] as List<dynamic>? ?? const <dynamic>[]).cast<Map<dynamic, dynamic>>())
        (method: p['method'] as String? ?? 'other', amount: _d(p['amount'])),
    ],
    items: <({String name, double quantity, double total})>[
      for (final Map<dynamic, dynamic> i
          in (j['items'] as List<dynamic>? ?? const <dynamic>[]).cast<Map<dynamic, dynamic>>())
        (name: i['description'] as String? ?? '', quantity: _d(i['quantity']), total: _d(i['lineTotal'])),
    ],
  );
}
