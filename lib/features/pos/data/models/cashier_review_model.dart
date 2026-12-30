import '../../domain/entities/cashier_review.dart';
import 'pos_shift_model.dart';

double _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;

/// Joins the counter orders with the payments on their invoices, so takings
/// are the money really received. The credit of an exchange is recorded as a
/// payment but is not money, so it is left out.
CashierReview cashierReviewFromJson(
    {required List<dynamic> orders,
    required List<dynamic> payments,
    required List<dynamic> members,
    List<dynamic> shifts = const <dynamic>[],
    List<dynamic> returns = const <dynamic>[]}) {
  final Map<String, String?> names = <String, String?>{
    for (final Map<dynamic, dynamic> m in members.cast<Map<dynamic, dynamic>>())
      m['userId'] as String: m['fullName'] as String?,
  };
  final Map<String, List<Map<dynamic, dynamic>>> paidBy = <String, List<Map<dynamic, dynamic>>>{};
  for (final Map<dynamic, dynamic> p in payments.cast<Map<dynamic, dynamic>>()) {
    final bool credit = p['method'] == 'other' && '${p['reference'] ?? ''}'.startsWith('RET-');
    final bool isVoid = (p['invoice'] as Map<dynamic, dynamic>?)?['status'] == 'void';
    if (credit || isVoid || p['invoice_id'] == null) continue;
    (paidBy[p['invoice_id'] as String] ??= <Map<dynamic, dynamic>>[]).add(p);
  }

  final List<CounterSale> sales = <CounterSale>[];
  final Map<String, double> byMethod = <String, double>{};
  final Map<String?, ({int sales, double taken, double cash})> people =
      <String?, ({int sales, double taken, double cash})>{};
  for (final Map<dynamic, dynamic> o in orders.cast<Map<dynamic, dynamic>>()) {
    if (o['status'] == 'draft') continue;
    final List<Map<dynamic, dynamic>> pays = paidBy[o['invoice_id']] ?? const <Map<dynamic, dynamic>>[];
    double paid = 0, cash = 0;
    for (final Map<dynamic, dynamic> p in pays) {
      final double amount = _d(p['amount']);
      final String method = p['method'] as String? ?? 'other';
      paid += amount;
      if (method == 'cash') cash += amount;
      byMethod[method] = (byMethod[method] ?? 0) + amount;
    }
    final bool cancelled = o['status'] == 'cancelled';
    final String? seller = o['created_by'] as String?;
    final ({int sales, double taken, double cash}) now = people[seller] ?? (sales: 0, taken: 0, cash: 0);
    people[seller] = (sales: now.sales + (cancelled ? 0 : 1), taken: now.taken + paid, cash: now.cash + cash);
    sales.add(CounterSale(
      orderId: o['id'] as String,
      number: o['order_number'] as String? ?? '',
      at: DateTime.parse(o['created_at'] as String).toLocal(),
      cancelled: cancelled,
      sellerId: seller,
      customer: (o['customer'] as Map<dynamic, dynamic>?)?['name'] as String?,
      paid: paid,
      value: _d(o['total']),
      items: <({double quantity, String name})>[
        for (final Map<dynamic, dynamic> i
            in (o['items'] as List<dynamic>? ?? const <dynamic>[]).cast<Map<dynamic, dynamic>>())
          (quantity: _d(i['quantity']), name: i['description'] as String? ?? ''),
      ],
    ));
  }
  sales.sort((CounterSale a, CounterSale b) => b.at.compareTo(a.at));
  return CashierReview(
    sales: sales,
    shifts: <PosShiftModel>[
      for (final Map<dynamic, dynamic> s in shifts.cast<Map<dynamic, dynamic>>())
        PosShiftModel.fromJson(s.cast<String, dynamic>()),
    ],
    returns: <CounterReturn>[
      for (final Map<dynamic, dynamic> x in returns.cast<Map<dynamic, dynamic>>())
        CounterReturn(
          orderId: x['order_id'] as String,
          number: x['return_number'] as String? ?? '',
          at: DateTime.parse(x['created_at'] as String).toLocal(),
          total: _d(x['total']),
          exchange: x['kind'] == 'exchange',
          by: x['recorded_by_name'] as String?,
          reason: x['reason'] as String?,
        ),
    ],
    byMethod: <({String method, double amount})>[
      for (final MapEntry<String, double> e in byMethod.entries) (method: e.key, amount: e.value)
    ]..sort((a, b) => b.amount.compareTo(a.amount)),
    cashiers: <CashierTotal>[
      for (final MapEntry<String?, ({int sales, double taken, double cash})> e in people.entries)
        CashierTotal(id: e.key, name: names[e.key], sales: e.value.sales, taken: e.value.taken, cash: e.value.cash),
    ]..sort((CashierTotal a, CashierTotal b) => b.taken.compareTo(a.taken)),
  );
}
