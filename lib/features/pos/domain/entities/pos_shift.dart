/// A cashier's shift. Fields match pos_shift_json: the money is counted by the
/// server from the payments this cashier took.
class PosShift {
  const PosShift({
    required this.id,
    required this.openingCash,
    required this.openedAt,
    this.closedAt,
    this.cashier,
    this.salesCount = 0,
    this.cashSales = 0,
    this.otherSales = 0,
    this.byMethod = const <String, double>{},
    this.cashRefunds = 0,
    this.otherRefunds = 0,
    this.returnsCount = 0,
    double? expectedCash,
    this.countedCash,
    this.difference,
    this.notes,
  }) : expectedCash = expectedCash ?? openingCash;

  final String id;
  final double openingCash;
  final DateTime openedAt;
  final DateTime? closedAt;
  final String? cashier;
  final int salesCount;
  final double cashSales;
  final double otherSales;
  final Map<String, double> byMethod;
  final double cashRefunds;
  final double otherRefunds;
  final int returnsCount;

  /// What the drawer should hold now.
  final double expectedCash;
  final double? countedCash;
  final double? difference;
  final String? notes;

  bool get isOpen => closedAt == null;
}
