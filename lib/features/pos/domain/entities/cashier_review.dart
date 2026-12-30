import 'pos_shift.dart';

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

/// Goods a customer brought back.
class CounterReturn {
  const CounterReturn({
    required this.orderId,
    required this.number,
    required this.at,
    required this.total,
    this.exchange = false,
    this.by,
    this.reason,
  });
  final String orderId;
  final String number;
  final DateTime at;
  final double total;

  /// Paid for other goods instead of being given back.
  final bool exchange;

  /// Who recorded it.
  final String? by;
  final String? reason;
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
  const CashierReview(
      {required this.sales,
      required this.byMethod,
      required this.cashiers,
      this.shifts = const <PosShift>[],
      this.returns = const <CounterReturn>[]});

  /// Newest first.
  final List<CounterSale> sales;

  /// Largest first.
  final List<({String method, double amount})> byMethod;

  /// Whoever took the most first.
  final List<CashierTotal> cashiers;

  /// Open drawers first, then the closed ones.
  final List<PosShift> shifts;

  /// Newest first.
  final List<CounterReturn> returns;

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
