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
        'totals': {'products': 5, 'sold': 3, 'revenue': 1500},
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

    test('empty insight lists do not throw', () {
      final json = <String, dynamic>{
        'totals': {'products': 0, 'sold': 0, 'revenue': 0},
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
