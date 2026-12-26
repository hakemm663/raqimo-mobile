/// Why stock changed. Names in brackets are the server's.
enum StockReason {
  purchase('purchase'),
  sale('sale'),

  /// Taken out when an order is confirmed.
  orderReserve('order_reserve'),

  /// Put back when an order is cancelled.
  orderRelease('order_release'),
  customerReturn('return'),
  adjustment('adjustment');

  const StockReason(this.wire);
  final String wire;

  static StockReason of(String? wire) => values.firstWhere((StockReason r) => r.wire == wire, orElse: () => adjustment);
}

class StockMovement {
  const StockMovement({
    required this.id,
    required this.productId,
    required this.productName,
    required this.change,
    required this.reason,
    required this.at,
    this.note,
    this.orderId,
    this.byId,
  });
  final String id;
  final String productId;
  final String productName;

  /// Above 0 came in, below 0 went out.
  final double change;
  final StockReason reason;
  final DateTime at;
  final String? note;

  /// The sale or order that moved it.
  final String? orderId;
  final String? byId;
}

/// Stock received together, with one expiry date.
class StockBatch {
  const StockBatch(
      {required this.id,
      required this.productId,
      required this.productName,
      required this.left,
      required this.expires,
      this.number});
  final String id;
  final String productId;
  final String productName;
  final double left;
  final DateTime expires;
  final String? number;

  /// Below 0 once it expired; 0 on its last day.
  int daysLeft(DateTime now) => DateTime.utc(expires.year, expires.month, expires.day)
      .difference(DateTime.utc(now.year, now.month, now.day))
      .inDays;
}

/// A delivery line for a product that keeps expiry dates.
class ReceiveBatchItem {
  const ReceiveBatchItem(
      {required this.productId, required this.quantity, required this.expires, this.number, this.cost, this.note});
  final String productId;
  final double quantity;
  final DateTime expires;
  final String? number;
  final double? cost;
  final String? note;
}

class StockChange {
  const StockChange({required this.productId, required this.change, required this.reason, this.note});
  final String productId;
  final double change;
  final StockReason reason;
  final String? note;
}
