import '../../domain/entities/home_summary.dart';

/// Maps the backend `GET /reports/home-dashboard` payload (reports.service.ts
/// `homeDashboard`) onto [HomeSummary]. The backend is the single source of
/// truth: it returns the KPI amounts AND the period-over-period change %s in
/// one call, so mobile and web show identical numbers with no client math.
///
/// Change %s are nullable here: a 0 (the backend's value when the prior period
/// has no basis) is mapped to null so the UI HIDES the chip rather than showing
/// a dead "0.0%". A real, non-zero change flows through and renders coloured.
class HomeSummaryModel extends HomeSummary {
  const HomeSummaryModel({
    required super.netProfit,
    required super.revenue,
    required super.collected,
    required super.expenses,
    required super.outstanding,
    required super.outstandingInvoiceCount,
    required super.collectionRate,
    super.netProfitChangePct,
    super.revenueChangePct,
    super.collectedChangePct,
    super.expensesChangePct,
    super.currencyCode,
  });

  factory HomeSummaryModel.fromJson(Map<String, dynamic> json) {
    double num0(dynamic v) => (v as num?)?.toDouble() ?? 0;
    // Treat a null/absent OR flat-zero change as "nothing to show" → the chip
    // hides instead of rendering a meaningless 0.0%.
    double? nz(dynamic v) {
      final double d = (v as num?)?.toDouble() ?? 0;
      return d == 0 ? null : d;
    }

    return HomeSummaryModel(
      netProfit: num0(json['net_profit']),
      revenue: num0(json['revenue']),
      collected: num0(json['collected']),
      expenses: num0(json['expenses']),
      outstanding: num0(json['outstanding']),
      outstandingInvoiceCount: (json['outstanding_invoice_count'] as num?)?.toInt() ?? 0,
      collectionRate: num0(json['collection_rate']),
      // Hero always renders a "vs last month" line; 0 → "No change".
      netProfitChangePct: num0(json['net_profit_change_pct']),
      revenueChangePct: nz(json['revenue_change_pct']),
      collectedChangePct: nz(json['collected_change_pct']),
      expensesChangePct: nz(json['expenses_change_pct']),
      currencyCode: json['currency_code'] as String? ?? 'EGP',
    );
  }
}
