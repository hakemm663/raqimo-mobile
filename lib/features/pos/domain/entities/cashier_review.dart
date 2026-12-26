/// A counter sale as the manager reads it.
class CounterSale {
  const CounterSale({
    required this.orderId,
    required this.number,
    required this.at,
    required this.items,
    required this.cancelled,
    this.sellerId,
    this.customer,
    this.paid = 0,
    this.value = 0,
  });
  final String orderId;
  final String number;
  final DateTime at;

  /// "2 × Mint tea"
  final List<({double quantity, String name})> items;
  final bool cancelled;
  final String? sellerId;
  final String? customer;

  /// Money received for it, VAT included.
  final double paid;

  /// Goods sold, before VAT and discount.
  final double value;

  bool get isUnpaid => !cancelled && paid == 0 && value > 0;
}

class CashierTotal {
  const CashierTotal(
      {required this.id, required this.name, required this.sales, required this.taken, required this.cash});
  final String? id;

  /// Null when this person is no longer in the team.
  final String? name;
  final int sales;
  final double taken;
  final double cash;
}

/// Counter sales of a period, by the person who made them.
class CashierReview {
  const CashierReview({required this.sales, required this.byMethod, required this.cashiers});

  /// Newest first.
  final List<CounterSale> sales;

  /// Largest first.
  final List<({String method, double amount})> byMethod;

  /// Whoever took the most first.
  final List<CashierTotal> cashiers;

  double get taken => byMethod.fold(0, (double a, m) => a + m.amount);
  int get count => sales.where((CounterSale s) => !s.cancelled).length;
  int get unpaid => sales.where((CounterSale s) => s.isUnpaid).length;

  String? nameOf(String? id) {
    for (final CashierTotal c in cashiers) {
      if (c.id == id) return c.name;
    }
    return null;
  }
}
