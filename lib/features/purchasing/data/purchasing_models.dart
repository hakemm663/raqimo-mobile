import '../domain/purchasing.dart';

typedef Json = Map<String, dynamic>;

double _number(Object? v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
String? _text(Object? v) => v is String && v.trim().isNotEmpty ? v.trim() : null;
DateTime? _day(Object? v) => v is String ? DateTime.tryParse(v) : null;
List<Json> _rows(Object? v) => v is List ? v.whereType<Json>().toList() : const <Json>[];
String dayText(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

BuySuggestion suggestionFromJson(Json j) {
  final double free = _number(j['on_hand']) - _number(j['held']);
  return BuySuggestion(
    productId: j['product_id'] as String,
    name: j['name'] as String? ?? '',
    free: free > 0 ? free : 0,
    onOrder: _number(j['on_order']),
    perDay: _number(j['per_day']),
    daysLeft: j['days_left'] == null ? null : _number(j['days_left']),
    supplierId: _text(j['supplier_id']),
    supplierName: _text(j['supplier_name']),
    unitCost: j['unit_cost'] == null ? null : _number(j['unit_cost']),
    leadDays: _number(j['lead_days']).round(),
    quantity: _number(j['suggested_qty']),
  );
}

Supplier supplierFromJson(Json j) => Supplier(
      id: j['id'] as String,
      name: j['name'] as String? ?? '',
      contactName: _text(j['contact_name']),
      phone: _text(j['phone']),
      email: _text(j['email']),
      paymentTerms: _text(j['payment_terms']),
      products: <SupplierProduct>[
        for (final Json p in _rows(j['products']))
          SupplierProduct(
            productId: p['product_id'] as String,
            name: (p['product'] as Json?)?['name'] as String? ?? '',
            unitCost: _number(p['unit_cost']),
            leadDays: _number(p['lead_days']).round(),
          ),
      ],
    );

/// Empty fields are left out for a new supplier. For an old one they clear what
/// was there.
Json supplierToJson(SupplierDraft d, {required bool isNew}) => <String, dynamic>{
      for (final (String key, String value) in <(String, String)>[
        ('name', d.name),
        ('contactName', d.contactName),
        ('phone', d.phone),
        ('email', d.email),
        ('paymentTerms', d.paymentTerms),
      ])
        if (!isNew || value.trim().isNotEmpty) key: value.trim(),
    };

PurchaseOrder purchaseFromJson(Json j) {
  final Json? supplier = j['supplier'] as Json?;
  return PurchaseOrder(
    id: j['id'] as String,
    number: j['number'] as String? ?? '',
    status: switch (j['status']) {
      'part_received' => PurchaseStatus.partReceived,
      final Object? s => PurchaseStatus.values.asNameMap()[s] ?? PurchaseStatus.draft,
    },
    currency: j['currency_code'] as String? ?? 'EGP',
    createdAt: _day(j['created_at'])?.toLocal() ?? DateTime(2000),
    supplierName: _text(supplier?['name']),
    supplierPhone: _text(supplier?['phone']),
    reason: _text(j['reason']),
    expectedOn: _day(j['expected_date']),
    lines: <PurchaseLine>[
      for (final Json i in _rows(j['items']))
        PurchaseLine(
          id: i['id'] as String,
          productId: _text(i['product_id']),
          name: i['description'] as String? ?? '',
          quantity: _number(i['quantity']),
          unitCost: _number(i['unit_cost']),
          received: _number(i['received_qty']),
          rejected: _number(i['rejected_qty']),
        ),
    ],
    receipts: <PurchaseReceipt>[
      for (final Json r in _rows(j['receipts']))
        (
          at: _day(r['created_at'])?.toLocal() ?? DateTime(2000),
          good: _rows(r['lines']).fold<double>(0, (double s, Json l) => s + _number(l['received'])),
          bad: _rows(r['lines']).fold<double>(0, (double s, Json l) => s + _number(l['rejected'])),
        ),
    ]..sort((PurchaseReceipt a, PurchaseReceipt b) => b.at.compareTo(a.at)),
  );
}

Json purchaseToJson(PurchaseDraft d) => <String, dynamic>{
      if (d.supplierId != null) 'supplierId': d.supplierId,
      if (d.expectedOn != null) 'expectedDate': dayText(d.expectedOn!),
      'items': <Json>[
        for (final PurchaseDraftLine l in d.lines)
          <String, dynamic>{
            'productId': l.productId,
            'description': l.name,
            'quantity': l.quantity,
            'unitCost': l.unitCost,
          },
      ],
    };

Json receiveToJson(ReceiveLine l) => <String, dynamic>{
      'itemId': l.itemId,
      'received': l.good,
      'rejected': l.bad,
      if (l.expiry != null) 'expiryDate': dayText(l.expiry!),
    };
