import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/home/data/models/home_summary_model.dart';

void main() {
  group('HomeSummaryModel.fromJson', () {
    test('maps the full home-dashboard payload including real change %s', () {
      final HomeSummaryModel s = HomeSummaryModel.fromJson(<String, dynamic>{
        'net_profit': 38618,
        'net_profit_change_pct': 12.4,
        'revenue': 70338,
        'revenue_change_pct': -8.1,
        'collected': 61218,
        'collected_change_pct': 5.0,
        'expenses': 22600,
        'expenses_change_pct': 3.2,
        'outstanding': 9120,
        'outstanding_invoice_count': 1,
        'collection_rate': 87,
        'currency_code': 'EGP',
      });

      expect(s.netProfit, 38618);
      expect(s.revenue, 70338);
      expect(s.collected, 61218);
      expect(s.expenses, 22600);
      expect(s.outstanding, 9120);
      expect(s.outstandingInvoiceCount, 1);
      expect(s.collectionRate, 87);
      expect(s.currencyCode, 'EGP');
      expect(s.netProfitChangePct, 12.4);
      expect(s.revenueChangePct, -8.1);
      expect(s.collectedChangePct, 5.0);
      expect(s.expensesChangePct, 3.2);
    });

    test('stat-card flat-zero change hides the chip (nz maps 0 -> null)', () {
      final HomeSummaryModel s = HomeSummaryModel.fromJson(<String, dynamic>{
        'revenue': 100,
        'revenue_change_pct': 0,
        'collected': 100,
        'collected_change_pct': 0,
        'expenses': 50,
        'expenses_change_pct': 0,
      });

      expect(s.revenueChangePct, isNull);
      expect(s.collectedChangePct, isNull);
      expect(s.expensesChangePct, isNull);
    });

    test('hero change is null when the backend sends no prior basis', () {
      // No net_cash_change_pct / net_profit_change_pct in the payload => there
      // is no comparison, so the hero HIDES the chip (METRICS.md §6).
      final HomeSummaryModel s = HomeSummaryModel.fromJson(<String, dynamic>{
        'net_cash': 500,
      });
      expect(s.netProfitChangePct, isNull);
    });

    test('hero change preserves a real 0 (distinct from null -> "No change")',
        () {
      final HomeSummaryModel s = HomeSummaryModel.fromJson(<String, dynamic>{
        'net_cash_change_pct': 0,
      });
      expect(s.netProfitChangePct, 0);
    });

    test('collection_rate is null when absent -> render "—", never 0%', () {
      final HomeSummaryModel s = HomeSummaryModel.fromJson(<String, dynamic>{});
      expect(s.collectionRate, isNull);
    });

    test('defaults missing amount fields to 0 and currency to EGP', () {
      final HomeSummaryModel s = HomeSummaryModel.fromJson(<String, dynamic>{});

      expect(s.netProfit, 0);
      expect(s.revenue, 0);
      expect(s.outstandingInvoiceCount, 0);
      expect(s.revenueChangePct, isNull);
      expect(s.currencyCode, 'EGP');
    });
  });
}
