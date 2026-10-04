/// A saved product or service the business sells.
///
/// Mirrors the backend `products` table with the rollup columns
/// (`times_sold`, `total_qty`, `total_revenue`, `last_sold_at`) that the
/// invoice-items trigger keeps up to date automatically.
class Product {
  const Product({
    required this.id,
    required this.name,
    this.nameAr,
    this.unit,
    required this.unitPrice,
    this.costPrice,
    this.vatRate,
    required this.isActive,
    required this.timesSold,
    required this.totalQty,
    required this.totalRevenue,
    this.lastSoldAt,
  });

  final String id;
  final String name;
  final String? nameAr;

  /// Backend enum: unit | hour | day | kg | litre | piece | service
  final String? unit;
  final double unitPrice;

  /// Private cost / buying price — used for margin intelligence only.
  /// Never surfaced to a customer.
  final double? costPrice;
  final double? vatRate;
  final bool isActive;

  // -- Sales rollups (maintained by a DB trigger, read-only on the client) --
  final int timesSold;
  final double totalQty;
  final double totalRevenue;
  final DateTime? lastSoldAt;

  static double _dbl(dynamic v) =>
      v == null ? 0.0 : (v is num ? v.toDouble() : double.tryParse(v.toString()) ?? 0.0);

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        nameAr: json['name_ar'] as String?,
        unit: json['unit'] as String?,
        unitPrice: _dbl(json['unit_price']),
        costPrice: json['cost_price'] != null ? _dbl(json['cost_price']) : null,
        vatRate: json['vat_rate'] != null ? _dbl(json['vat_rate']) : null,
        isActive: json['is_active'] as bool? ?? true,
        timesSold: (json['times_sold'] as num?)?.toInt() ?? 0,
        totalQty: _dbl(json['total_qty']),
        totalRevenue: _dbl(json['total_revenue']),
        lastSoldAt: json['last_sold_at'] != null
            ? DateTime.tryParse(json['last_sold_at'] as String)?.toLocal()
            : null,
      );

  Map<String, dynamic> toCreatePayload() => <String, dynamic>{
        'name': name,
        if (nameAr != null && nameAr!.isNotEmpty) 'nameAr': nameAr,
        if (unit != null) 'unit': unit,
        'unitPrice': unitPrice,
        if (costPrice != null) 'costPrice': costPrice,
        if (vatRate != null) 'vatRate': vatRate,
        if (!isActive) 'isActive': false,
      };

  Map<String, dynamic> toUpdatePayload() => <String, dynamic>{
        'name': name,
        if (nameAr != null) 'nameAr': nameAr ?? '',
        if (unit != null) 'unit': unit,
        'unitPrice': unitPrice,
        'costPrice': costPrice,
        if (vatRate != null) 'vatRate': vatRate,
        'isActive': isActive,
      };
}

/// One product row enriched with margin intelligence — returned by
/// `GET /products/insights`.
class ProductInsightItem {
  const ProductInsightItem({
    required this.product,
    this.unitMargin,
    this.marginPct,
  });

  final Product product;

  /// `unitPrice − costPrice` — null when `costPrice` is absent.
  final double? unitMargin;

  /// Gross margin percentage (0–100) — null when `costPrice` is absent.
  final double? marginPct;

  static ProductInsightItem fromJson(Map<String, dynamic> json) =>
      ProductInsightItem(
        product: Product.fromJson(json),
        unitMargin: json['unit_margin'] != null
            ? (json['unit_margin'] as num).toDouble()
            : null,
        marginPct: json['margin_pct'] != null
            ? (json['margin_pct'] as num).toDouble()
            : null,
      );
}

/// Aggregated product intelligence — returned by `GET /products/insights`.
///
/// All lists are already sorted and capped by the backend (top 5).
class ProductInsights {
  const ProductInsights({
    required this.totalProducts,
    required this.totalSold,
    required this.totalRevenue,
    required this.bestSellers,
    required this.marginLeaders,
    required this.slowMovers,
    required this.missingCost,
  });

  /// Number of saved products/services (active + inactive).
  final int totalProducts;

  /// Products with at least one sale.
  final int totalSold;

  /// Cumulative revenue across all products.
  final double totalRevenue;

  /// Top 5 by total_revenue.
  final List<ProductInsightItem> bestSellers;

  /// Top 5 by gross margin %.
  final List<ProductInsightItem> marginLeaders;

  /// Products last sold more than 60 days ago.
  final List<ProductInsightItem> slowMovers;

  /// Products with sales but no cost price set ("add cost to see real profit").
  final List<ProductInsightItem> missingCost;

  factory ProductInsights.fromJson(Map<String, dynamic> json) {
    List<ProductInsightItem> toItems(dynamic raw) =>
        (raw is List ? raw : const [])
            .map((e) => ProductInsightItem.fromJson(
                (e as Map).cast<String, dynamic>()))
            .toList(growable: false);

    final totals = json['totals'] as Map<String, dynamic>? ?? const {};
    return ProductInsights(
      totalProducts: (totals['products'] as num?)?.toInt() ?? 0,
      totalSold: (totals['sold'] as num?)?.toInt() ?? 0,
      totalRevenue: (totals['revenue'] as num?)?.toDouble() ?? 0.0,
      bestSellers: toItems(json['bestSellers']),
      marginLeaders: toItems(json['marginLeaders']),
      slowMovers: toItems(json['slowMovers']),
      missingCost: toItems(json['missingCost']),
    );
  }
}
