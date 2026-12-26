import 'cart.dart' show money2;

/// The receipt returned by POST /commerce/orders/{id}/checkout.
/// Fields are from invoiceOrder.receipt in commerce.service.ts.
class CheckoutReceipt {
  final String invoiceId;
  final String orderNumber;
  final double total; // required — parse failure if absent
  final String currency;
  final bool paid;
  final String? method;

  const CheckoutReceipt({
    required this.invoiceId,
    required this.orderNumber,
    required this.total,
    required this.currency,
    required this.paid,
    this.method,
  });
}

class PosSaleItem {
  final String? productId; // product_id (snake_case from order_items)
  final String description;
  final int quantity;
  final double unitPrice; // unit_price
  final double lineTotal; // line_total

  const PosSaleItem({
    this.productId,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });
}

/// A completed POS sale. Built from invoiceOrder {order, receipt}.
class PosSale {
  final String id; // order id
  final List<PosSaleItem> items;
  final double total; // required — from order.total
  final String currency; // from order.currency_code
  final CheckoutReceipt receipt;
  final DateTime createdAt;

  const PosSale({
    required this.id,
    required this.items,
    required this.total,
    required this.currency,
    required this.receipt,
    required this.createdAt,
  });
}

/// Input line for a return. What is SENT to the backend.
class PosReturnLine {
  final String orderItemId;
  final int quantity;
  const PosReturnLine({required this.orderItemId, required this.quantity});
}

/// An item line in a completed return receipt (pos_return_json.items).
class PosReturnItemLine {
  final String description;
  final double quantity;
  final double unitPrice;
  final double lineTotal;
  const PosReturnItemLine({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });
}

/// A completed return. Fields match pos_return_json exactly.
class PosReturn {
  final String id;
  final String returnNumber;
  final String kind; // refund | exchange
  final DateTime createdAt;
  final String orderNumber;
  final String? invoiceNumber;
  final String currency;
  final double vatRate;
  final double subtotal; // required
  final double vatAmount; // required
  final double total; // required
  final double refunded;
  final String? refundMethod;
  final double creditApplied;
  final String? reason;
  final String? cashier;
  final List<PosReturnItemLine> items;

  const PosReturn({
    required this.id,
    required this.returnNumber,
    required this.kind,
    required this.createdAt,
    required this.orderNumber,
    this.invoiceNumber,
    required this.currency,
    required this.vatRate,
    required this.subtotal,
    required this.vatAmount,
    required this.total,
    required this.refunded,
    this.refundMethod,
    required this.creditApplied,
    this.reason,
    this.cashier,
    required this.items,
  });
}

/// A completed exchange. Fields match the pos_exchange return exactly:
/// {return: pos_return_json, invoiceId, total, creditApplied, due, refund}.
class PosExchange {
  final PosReturn posReturn;
  final String invoiceId;
  final double total; // required
  final double creditApplied;
  final double due;
  final double refund;

  const PosExchange({
    required this.posReturn,
    required this.invoiceId,
    required this.total,
    required this.creditApplied,
    required this.due,
    required this.refund,
  });
}

/// A return lookup result. Fields match pos_return_lookup exactly.
class ReturnLookupLine {
  final String orderItemId;
  final String? productId;
  final String description;
  final double quantity;
  final double unitPrice;
  final double returned;
  const ReturnLookupLine({
    required this.orderItemId,
    this.productId,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.returned,
    this.vatRate,
  });

  /// This line's own VAT %.
  final double? vatRate;

  /// How many can still come back.
  int get left => (quantity - returned).floor().clamp(0, 1 << 30);
}

class ReturnLookup {
  final String orderId;
  final String orderNumber;
  final String? invoiceNumber;
  final String? invoiceStatus;
  final DateTime? issuedAt;
  final String? customer;
  final String currency;
  final double vatRate;
  final double total; // required
  final double returnedTotal;
  final List<ReturnLookupLine> lines;

  const ReturnLookup({
    required this.orderId,
    required this.orderNumber,
    this.invoiceNumber,
    this.invoiceStatus,
    this.issuedAt,
    this.customer,
    required this.currency,
    required this.vatRate,
    required this.total,
    required this.returnedTotal,
    this.subtotal,
    this.discount = 0,
    required this.lines,
  });

  /// Before discount and VAT; null from an older server.
  final double? subtotal;
  final double discount;

  bool get isPaid => invoiceStatus == 'paid';
  bool get nothingLeft => lines.every((ReturnLookupLine l) => l.left == 0);

  /// What [take] is worth to the customer: VAT added and the sale's own
  /// discount taken off, as `pos_return_make` does. The server's figure is final.
  double valueOf(Map<String, int> take) {
    double base = 0, weighted = 0;
    for (final ReturnLookupLine l in lines) {
      final double amount = (take[l.orderItemId] ?? 0) * l.unitPrice;
      base += amount;
      weighted += amount * (l.vatRate ?? vatRate) / 100;
    }
    final double sub = subtotal ?? lines.fold(0, (double a, ReturnLookupLine l) => a + l.quantity * l.unitPrice);
    final double keep = sub > 0 ? (sub - discount) / sub : 0;
    final double value = money2(money2(base * keep) + money2(weighted * keep));
    final double left = money2(total - returnedTotal);
    return value > left ? left : value;
  }
}
