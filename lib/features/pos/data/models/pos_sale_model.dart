import '../../domain/entities/pos_sale.dart';

class CheckoutReceiptModel extends CheckoutReceipt {
  const CheckoutReceiptModel({
    required super.invoiceId,
    required super.orderNumber,
    required super.total,
    required super.currency,
    required super.paid,
    super.method,
  });

  /// Parses invoiceOrder.receipt from commerce.service.ts.
  factory CheckoutReceiptModel.fromJson(Map<String, dynamic> json) {
    final rawTotal = json['total'];
    if (rawTotal == null) {
      throw const FormatException('checkout receipt missing total');
    }
    return CheckoutReceiptModel(
      invoiceId: json['invoiceId'] as String,
      orderNumber: json['orderNumber'] as String? ?? '',
      total: (rawTotal as num).toDouble(),
      currency: json['currency'] as String,
      paid: json['paid'] as bool? ?? false,
      method: json['method'] as String?,
    );
  }
}

class PosSaleItemModel extends PosSaleItem {
  const PosSaleItemModel({
    super.productId,
    required super.description,
    required super.quantity,
    required super.unitPrice,
    required super.lineTotal,
  });

  /// order_items columns are snake_case (from ORDER_SELECT in commerce.service.ts).
  factory PosSaleItemModel.fromJson(Map<String, dynamic> json) {
    final rawUnit = json['unit_price'];
    final rawLine = json['line_total'];
    if (rawUnit == null) throw const FormatException('order_item missing unit_price');
    if (rawLine == null) throw const FormatException('order_item missing line_total');
    return PosSaleItemModel(
      productId: json['product_id'] as String?,
      description: json['description'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: (rawUnit as num).toDouble(),
      lineTotal: (rawLine as num).toDouble(),
    );
  }
}

class PosSaleModel extends PosSale {
  const PosSaleModel({
    required super.id,
    required super.items,
    required super.total,
    required super.currency,
    required super.receipt,
    required super.createdAt,
  });

  /// Built from invoiceOrder = {order, receipt}.
  /// order.total is required; missing = parse failure.
  factory PosSaleModel.fromInvoiceOrder(Map<String, dynamic> invoiceOrder) {
    final Map<String, dynamic> order =
        invoiceOrder['order'] as Map<String, dynamic>;
    final Map<String, dynamic> receiptJson =
        invoiceOrder['receipt'] as Map<String, dynamic>;

    final rawTotal = order['total'];
    if (rawTotal == null) throw const FormatException('order missing total');

    final rawItems = order['items'] as List<dynamic>? ?? [];
    return PosSaleModel(
      id: order['id'] as String,
      items: rawItems
          .map((e) => PosSaleItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (rawTotal as num).toDouble(),
      currency: order['currency_code'] as String,
      receipt: CheckoutReceiptModel.fromJson(receiptJson),
      createdAt: DateTime.parse(order['created_at'] as String),
    );
  }
}

class PosReturnItemLineModel extends PosReturnItemLine {
  const PosReturnItemLineModel({
    required super.description,
    required super.quantity,
    required super.unitPrice,
    required super.lineTotal,
  });

  /// pos_return_json.items: {description, quantity, unitPrice, lineTotal}.
  factory PosReturnItemLineModel.fromJson(Map<String, dynamic> json) {
    final rawUnit = json['unitPrice'];
    final rawLine = json['lineTotal'];
    if (rawUnit == null) throw const FormatException('return item missing unitPrice');
    if (rawLine == null) throw const FormatException('return item missing lineTotal');
    return PosReturnItemLineModel(
      description: json['description'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unitPrice: (rawUnit as num).toDouble(),
      lineTotal: (rawLine as num).toDouble(),
    );
  }
}

class PosReturnModel extends PosReturn {
  const PosReturnModel({
    required super.id,
    required super.returnNumber,
    required super.kind,
    required super.createdAt,
    required super.orderNumber,
    super.invoiceNumber,
    required super.currency,
    required super.vatRate,
    required super.subtotal,
    required super.vatAmount,
    required super.total,
    required super.refunded,
    super.refundMethod,
    required super.creditApplied,
    super.reason,
    super.cashier,
    required super.items,
  });

  /// Parses pos_return_json exactly.
  factory PosReturnModel.fromJson(Map<String, dynamic> json) {
    final rawSubtotal = json['subtotal'];
    final rawVat = json['vatAmount'];
    final rawTotal = json['total'];
    if (rawSubtotal == null) throw const FormatException('pos_return_json missing subtotal');
    if (rawVat == null) throw const FormatException('pos_return_json missing vatAmount');
    if (rawTotal == null) throw const FormatException('pos_return_json missing total');

    final rawItems = json['items'] as List<dynamic>? ?? [];
    return PosReturnModel(
      id: json['id'] as String,
      returnNumber: json['returnNumber'] as String,
      kind: json['kind'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      orderNumber: json['orderNumber'] as String? ?? '',
      invoiceNumber: json['invoiceNumber'] as String?,
      currency: json['currency'] as String,
      vatRate: (json['vatRate'] as num? ?? 0).toDouble(),
      subtotal: (rawSubtotal as num).toDouble(),
      vatAmount: (rawVat as num).toDouble(),
      total: (rawTotal as num).toDouble(),
      refunded: (json['refunded'] as num? ?? 0).toDouble(),
      refundMethod: json['refundMethod'] as String?,
      creditApplied: (json['creditApplied'] as num? ?? 0).toDouble(),
      reason: json['reason'] as String?,
      cashier: json['cashier'] as String?,
      items: rawItems
          .map((e) =>
              PosReturnItemLineModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PosExchangeModel extends PosExchange {
  const PosExchangeModel({
    required super.posReturn,
    required super.invoiceId,
    required super.total,
    required super.creditApplied,
    required super.due,
    required super.refund,
  });

  /// Parses pos_exchange return: {return, invoiceId, total, creditApplied, due, refund}.
  factory PosExchangeModel.fromJson(Map<String, dynamic> json) {
    final rawTotal = json['total'];
    if (rawTotal == null) throw const FormatException('pos_exchange missing total');
    return PosExchangeModel(
      posReturn:
          PosReturnModel.fromJson(json['return'] as Map<String, dynamic>),
      invoiceId: json['invoiceId'] as String,
      total: (rawTotal as num).toDouble(),
      creditApplied: (json['creditApplied'] as num? ?? 0).toDouble(),
      due: (json['due'] as num? ?? 0).toDouble(),
      refund: (json['refund'] as num? ?? 0).toDouble(),
    );
  }
}

class ReturnLookupLineModel extends ReturnLookupLine {
  const ReturnLookupLineModel({
    required super.orderItemId,
    super.productId,
    required super.description,
    required super.quantity,
    required super.unitPrice,
    required super.returned,
    super.vatRate,
  });

  /// pos_return_lookup lines: {orderItemId, productId, description, quantity, unitPrice, returned}.
  factory ReturnLookupLineModel.fromJson(Map<String, dynamic> json) {
    final rawUnit = json['unitPrice'];
    if (rawUnit == null) throw const FormatException('return lookup line missing unitPrice');
    return ReturnLookupLineModel(
      orderItemId: json['orderItemId'] as String,
      productId: json['productId'] as String?,
      description: json['description'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unitPrice: (rawUnit as num).toDouble(),
      returned: (json['returned'] as num? ?? 0).toDouble(),
      vatRate: (json['vatRate'] as num?)?.toDouble(),
    );
  }
}

class ReturnLookupModel extends ReturnLookup {
  const ReturnLookupModel({
    required super.orderId,
    required super.orderNumber,
    super.invoiceNumber,
    super.invoiceStatus,
    super.issuedAt,
    super.customer,
    required super.currency,
    required super.vatRate,
    required super.total,
    required super.returnedTotal,
    super.subtotal,
    super.discount,
    required super.lines,
  });

  factory ReturnLookupModel.fromJson(Map<String, dynamic> json) {
    final rawTotal = json['total'];
    if (rawTotal == null) throw const FormatException('pos_return_lookup missing total');
    final rawLines = json['lines'] as List<dynamic>? ?? [];
    return ReturnLookupModel(
      orderId: json['orderId'] as String,
      orderNumber: json['orderNumber'] as String? ?? '',
      invoiceNumber: json['invoiceNumber'] as String?,
      invoiceStatus: json['invoiceStatus'] as String?,
      issuedAt: json['issuedAt'] != null
          ? DateTime.parse(json['issuedAt'] as String).toLocal()
          : null,
      customer: json['customer'] as String?,
      currency: json['currency'] as String,
      vatRate: (json['vatRate'] as num? ?? 0).toDouble(),
      total: (rawTotal as num).toDouble(),
      returnedTotal: (json['returnedTotal'] as num? ?? 0).toDouble(),
      subtotal: (json['subtotal'] as num?)?.toDouble(),
      discount: (json['discount'] as num? ?? 0).toDouble(),
      lines: rawLines
          .map((e) =>
              ReturnLookupLineModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
