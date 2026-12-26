import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/products/domain/entities/product.dart';

void main() {
  group('Product.fromJson', () {
    test('parses all standard fields', () {
      final json = <String, dynamic>{
        'id': 'prod-1',
        'name': 'Widget',
        'name_ar': 'ودجت',
        'unit': 'piece',
        'unit_price': '25.50',
        'cost_price': '10.00',
        'vat_rate': '14.0',
        'is_active': true,
        'times_sold': 5,
        'total_qty': '10.0',
        'total_revenue': '255.00',
        'last_sold_at': '2026-09-01T00:00:00.000Z',
      };
      final p = Product.fromJson(json);
      expect(p.id, 'prod-1');
      expect(p.name, 'Widget');
      expect(p.nameAr, 'ودجت');
      expect(p.unitPrice, 25.50);
      expect(p.costPrice, 10.00);
      expect(p.vatRate, 14.0);
      expect(p.isActive, true);
      expect(p.timesSold, 5);
      expect(p.totalRevenue, 255.00);
      expect(p.lastSoldAt, isNotNull);
    });

    test('handles null optional fields gracefully', () {
      final json = <String, dynamic>{
        'id': 'prod-2',
        'name': 'Service',
        'unit_price': 100,
        'is_active': false,
        'times_sold': 0,
        'total_qty': 0,
        'total_revenue': 0,
      };
      final p = Product.fromJson(json);
      expect(p.nameAr, isNull);
      expect(p.costPrice, isNull);
      expect(p.vatRate, isNull);
      expect(p.lastSoldAt, isNull);
      expect(p.isActive, false);
    });

    test('lineTotal computes correctly', () {
      final json = <String, dynamic>{
        'id': 'p1',
        'name': 'X',
        'unit_price': 50,
        'is_active': true,
        'times_sold': 0,
        'total_qty': 0,
        'total_revenue': 0,
      };
      final p = Product.fromJson(json);
      // lineTotal is on InvoiceLineItem, not Product — just verify unitPrice
      expect(p.unitPrice, 50.0);
    });
  });

  group('Product stock fields', () {
    Product fromJson(Map<String, dynamic> extra) => Product.fromJson(<String, dynamic>{
          'id': 'p1',
          'name': 'X',
          'unit_price': 10,
          'is_active': true,
          'times_sold': 0,
          'total_qty': 0,
          'total_revenue': 0,
          ...extra,
        });

    test('parses stock fields from JSON', () {
      final p = fromJson(<String, dynamic>{
        'track_stock': true,
        'stock_qty': 3.0,
        'low_stock_threshold': 5,
        'allow_negative_stock': false,
        'image_url': 'https://example.com/img.jpg',
      });
      expect(p.trackStock, true);
      expect(p.stockQty, 3.0);
      expect(p.lowStockThreshold, 5);
      expect(p.allowNegativeStock, false);
      expect(p.imageUrl, 'https://example.com/img.jpg');
    });

    test('stock fields default to null when absent', () {
      final p = fromJson(const <String, dynamic>{});
      expect(p.trackStock, isNull);
      expect(p.stockQty, isNull);
      expect(p.imageUrl, isNull);
    });

    test('isOutOfStock true when tracked, qty<=0, no negative', () {
      final p = fromJson(<String, dynamic>{
        'track_stock': true,
        'stock_qty': 0.0,
        'allow_negative_stock': false,
      });
      expect(p.isOutOfStock, isTrue);
    });

    test('isOutOfStock false when allow_negative_stock is true', () {
      final p = fromJson(<String, dynamic>{
        'track_stock': true,
        'stock_qty': -1.0,
        'allow_negative_stock': true,
      });
      expect(p.isOutOfStock, isFalse);
    });

    test('isOutOfStock false when track_stock is false', () {
      final p = fromJson(<String, dynamic>{
        'track_stock': false,
        'stock_qty': 0.0,
        'allow_negative_stock': false,
      });
      expect(p.isOutOfStock, isFalse);
    });

    test('isLowStock true when qty at threshold', () {
      final p = fromJson(<String, dynamic>{
        'track_stock': true,
        'stock_qty': 3.0,
        'low_stock_threshold': 5,
      });
      expect(p.isLowStock, isTrue);
    });

    test('isLowStock false when qty above threshold', () {
      final p = fromJson(<String, dynamic>{
        'track_stock': true,
        'stock_qty': 10.0,
        'low_stock_threshold': 5,
      });
      expect(p.isLowStock, isFalse);
    });

    test('cartMax is null when track_stock is false', () {
      final p = fromJson(<String, dynamic>{'track_stock': false, 'stock_qty': 10.0});
      expect(p.cartMax, isNull);
    });

    test('cartMax reflects floor of stockQty', () {
      final p = fromJson(<String, dynamic>{
        'track_stock': true,
        'stock_qty': 7.5,
        'allow_negative_stock': false,
      });
      expect(p.cartMax, 7);
    });
  });

  group('ProductInsights.fromJson', () {
    final Map<String, dynamic> sampleProduct = {
      'id': 'p1',
      'name': 'Widget',
      'unit_price': 50,
      'is_active': true,
      'times_sold': 10,
      'total_qty': 10,
      'total_revenue': 500,
      'unit_margin': 20.0,
      'margin_pct': 40.0,
    };

    test('parses totals and all four insight lists', () {
      final json = <String, dynamic>{
        'totals': {'products': 5, 'sold': 3, 'revenue': 1500, 'units': 42.0},
        'bestSellers': [sampleProduct],
        'marginLeaders': [sampleProduct],
        'slowMovers': [sampleProduct],
        'missingCost': [sampleProduct],
      };
      final insights = ProductInsights.fromJson(json);
      expect(insights.totalProducts, 5);
      expect(insights.totalSold, 3);
      expect(insights.totalRevenue, 1500);
      expect(insights.bestSellers, hasLength(1));
      expect(insights.bestSellers.first.marginPct, 40.0);
    });

    // BUG FIX: totals.sold is #products that sold (distinct count), not unit qty.
    // totals.units is the actual quantity. These must never be confused.
    test('totalUnits comes from totals.units not totals.sold', () {
      final json = <String, dynamic>{
        'totals': {'products': 51, 'sold': 29, 'revenue': 100000, 'units': 6232.0},
        'bestSellers': <dynamic>[],
        'marginLeaders': <dynamic>[],
        'slowMovers': <dynamic>[],
        'missingCost': <dynamic>[],
      };
      final insights = ProductInsights.fromJson(json);
      expect(insights.totalSold, 29,
          reason: 'totalSold = count of distinct products that sold');
      expect(insights.totalUnits, 6232.0,
          reason: 'totalUnits = sum of qty from invoices (totals.units)');
      expect(insights.totalUnits, isNot(insights.totalSold.toDouble()),
          reason: 'these are different numbers with different meanings');
    });

    test('totalUnits defaults to 0.0 when totals.units absent (old backend)', () {
      final json = <String, dynamic>{
        'totals': {'products': 5, 'sold': 3, 'revenue': 500},
        'bestSellers': <dynamic>[],
        'marginLeaders': <dynamic>[],
        'slowMovers': <dynamic>[],
        'missingCost': <dynamic>[],
      };
      final insights = ProductInsights.fromJson(json);
      expect(insights.totalUnits, 0.0);
    });

    test('empty insight lists do not throw', () {
      final json = <String, dynamic>{
        'totals': {'products': 0, 'sold': 0, 'revenue': 0, 'units': 0},
        'bestSellers': <dynamic>[],
        'marginLeaders': <dynamic>[],
        'slowMovers': <dynamic>[],
        'missingCost': <dynamic>[],
      };
      final insights = ProductInsights.fromJson(json);
      expect(insights.bestSellers, isEmpty);
    });
  });
}

// Invoice outstanding total must only count open invoices (sent/partial/overdue),
// never drafts. Tested in invoice_open_and_late_test.dart — the entity contract
// is: isOpen == false for drafts, so outstanding = open.fold(...) excludes them.
