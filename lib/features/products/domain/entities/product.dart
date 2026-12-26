/// A saved product or service the business sells.
///
/// Mirrors the backend `products` table with the rollup columns
/// (`times_sold`, `total_qty`, `total_revenue`, `last_sold_at`) that the
/// invoice-items trigger keeps up to date automatically.
///
/// Stock fields (`track_stock`, `stock_qty`, `low_stock_threshold`,
/// `allow_negative_stock`) are present when the backend returns them (GET
/// /products selects '*'). They are all optional so that existing callers that
/// construct `Product` without them are not broken.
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
    // --- stock / image (additive) ---
    this.trackStock,
    this.trackBatches = false,
    this.stockQty,
    this.lowStockThreshold,
    this.allowNegativeStock,
    this.imageUrl,
    // --- variant ---
    this.parentId,
    this.variantLabel,
    this.sku,
    this.collection,
    this.rxOnly = false,
    this.nextExpiry,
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

  // -- Stock tracking (optional, populated when backend returns '*') ----------
  /// Whether inventory is tracked for this product.
  final bool? trackStock;

  /// Stock kept in batches with expiry dates (pharmacy).
  final bool trackBatches;

  /// Current on-hand quantity. Can be negative when [allowNegativeStock] is
  /// true (back-order behaviour). Null when [trackStock] is false/null.
  final double? stockQty;

  /// Show a "low stock" badge when [stockQty] is at or below this value.
  final int? lowStockThreshold;

  /// When true the cashier can sell past zero (back-order).
  final bool? allowNegativeStock;

  /// Remote URL of the product image (may be null — show placeholder instead).
  final String? imageUrl;

  /// Non-null when this product is a variant of a parent product.
  /// All variants sharing the same [parentId] are grouped in the list.
  final String? parentId;

  /// Short label that distinguishes this variant from siblings, e.g. "Red – L".
  final String? variantLabel;

  /// Barcode, or the shop's own code.
  final String? sku;

  /// The shop's own group, such as "Citrus".
  final String? collection;

  /// Sold on prescription only.
  final bool rxOnly;

  /// Earliest expiry date still on the shelf (stock kept in batches).
  final DateTime? nextExpiry;

  // ---------------------------------------------------------------------------

  /// A variant carries its parent's name, so its own label is added: "Shirt · Red".
  String get fullName => variantLabel == null || variantLabel!.isEmpty ? name : '$name · $variantLabel';

  /// True when stock tracking is on AND the current qty is zero or less AND
  /// back-ordering is not permitted.
  bool get isOutOfStock =>
      trackStock == true &&
      (stockQty ?? 0) <= 0 &&
      allowNegativeStock != true;

  /// True when stock tracking is on AND qty is positive AND at or under the
  /// threshold (so the cashier sees a "low stock" warning).
  bool get isLowStock =>
      trackStock == true &&
      stockQty != null &&
      stockQty! > 0 &&
      lowStockThreshold != null &&
      stockQty! <= lowStockThreshold!;

  /// Maximum units a cashier may add to a cart: null means no cap.
  int? get cartMax =>
      (trackStock == true && allowNegativeStock != true && stockQty != null)
          ? stockQty!.floor()
          : null;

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
        trackStock: json['track_stock'] as bool?,
        trackBatches: json['track_batches'] == true,
        stockQty: json['stock_qty'] != null ? _dbl(json['stock_qty']) : null,
        lowStockThreshold:
            (json['low_stock_threshold'] as num?)?.toInt(),
        allowNegativeStock: json['allow_negative_stock'] as bool?,
        imageUrl: json['image_url'] as String?,
        parentId: json['parent_id'] as String?,
        variantLabel: json['variant_label'] as String?,
        sku: json['sku'] as String?,
        collection: json['collection'] as String?,
        rxOnly: json['rx_only'] == true,
        nextExpiry: DateTime.tryParse(json['next_expiry'] as String? ?? ''),
      );

  Map<String, dynamic> toCreatePayload() => <String, dynamic>{
        'name': name,
        if (nameAr != null && nameAr!.isNotEmpty) 'nameAr': nameAr,
        if (unit != null) 'unit': unit,
        'unitPrice': unitPrice,
        if (costPrice != null) 'costPrice': costPrice,
        if (vatRate != null) 'vatRate': vatRate,
        if (!isActive) 'isActive': false,
        if (sku != null && sku!.isNotEmpty) 'sku': sku,
        if (trackStock != null) 'trackStock': trackStock,
        if (lowStockThreshold != null) 'lowStockThreshold': lowStockThreshold,
      };

  Map<String, dynamic> toUpdatePayload() => <String, dynamic>{
        'name': name,
        if (nameAr != null) 'nameAr': nameAr ?? '',
        if (unit != null) 'unit': unit,
        'unitPrice': unitPrice,
        'costPrice': costPrice,
        if (vatRate != null) 'vatRate': vatRate,
        'isActive': isActive,
        // Empty clears the code.
        if (sku != null) 'sku': sku,
        if (trackStock != null) 'trackStock': trackStock,
        if (lowStockThreshold != null) 'lowStockThreshold': lowStockThreshold,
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
    required this.totalUnits,
    required this.totalRevenue,
    required this.bestSellers,
    required this.marginLeaders,
    required this.slowMovers,
    required this.missingCost,
  });

  /// Number of saved products/services (active + inactive).
  final int totalProducts;

  /// Products with at least one sale (count of distinct products, NOT qty).
  /// Never show this as "units sold" — use [totalUnits] for unit quantity.
  final int totalSold;

  /// Total units sold: sum of `total_qty` across all products from issued
  /// invoices. This is `totals.units` from `/products/insights`. Use this
  /// when you want a quantity number (e.g. "6,232 units").
  final double totalUnits;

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
      totalUnits: (totals['units'] as num?)?.toDouble() ?? 0.0,
      totalRevenue: (totals['revenue'] as num?)?.toDouble() ?? 0.0,
      bestSellers: toItems(json['bestSellers']),
      marginLeaders: toItems(json['marginLeaders']),
      slowMovers: toItems(json['slowMovers']),
      missingCost: toItems(json['missingCost']),
    );
  }
}
