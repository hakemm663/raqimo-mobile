import '../../domain/entities/stock.dart';

double _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;

String _name(Map<dynamic, dynamic>? product) {
  final String name = product?['name'] as String? ?? '—';
  final String variant = product?['variant_label'] as String? ?? '';
  return variant.isEmpty ? name : '$name · $variant';
}

/// A `stock_movements` row with its product.
StockMovement stockMovementFromJson(Map<String, dynamic> j) => StockMovement(
      id: j['id'] as String,
      productId: j['product_id'] as String,
      productName: _name(j['product'] as Map<dynamic, dynamic>?),
      change: _d(j['qty_change']),
      reason: StockReason.of(j['reason'] as String?),
      at: DateTime.parse(j['created_at'] as String).toLocal(),
      note: j['note'] as String?,
      orderId: j['order_id'] as String?,
      byId: j['created_by'] as String?,
    );

/// A `product_batches` row with its product.
StockBatch stockBatchFromJson(Map<String, dynamic> j) => StockBatch(
      id: j['id'] as String,
      productId: j['product_id'] as String,
      productName: _name(j['product'] as Map<dynamic, dynamic>?),
      left: _d(j['qty_left']),
      expires: DateTime.parse(j['expiry_date'] as String),
      number: j['batch_no'] as String?,
    );
