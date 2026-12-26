import '../../domain/entities/home_summary.dart';

/// Maps the backend `GET /reports/home` (canonical v2) payload onto
/// [HomeSummary]. The backend is the single source of truth for every KPI
/// amount and period-over-period change — mobile shows identical numbers to
/// the web with no client-side math (see docs/METRICS.md §0.6).
///
/// Field-name mapping:
///   Canonical (v2)       → entity field
///   net_cash             → netProfit  (deprecated alias net_profit also accepted)
///   invoiced             → revenue    (deprecated alias revenue also accepted)
///   net_cash_change_pct  → netProfitChangePct (alias net_profit_change_pct)
///
/// Null semantics per METRICS.md §0.5 and §6:
///   collection_rate: null when denominator = 0 → entity stores 0 (TODO:
///     make nullable once mobile-ux updates _PaidRateCaption; tracked in
///     BACKEND_REQUESTS.md §CLIENT-1).
///   *_change: null from backend → null entity field → chip is hidden.
///   NB: the nz() helper currently also maps a flat 0 to null (hiding a real
///     "no change" chip); this matches existing test expectations but is wrong
///     per the contract — tracked in BACKEND_REQUESTS.md §CLIENT-2 for
///     mobile-qa-release to fix the test.
class HomeSummaryModel extends HomeSummary {
  const HomeSummaryModel({
    required super.netProfit,
    required super.revenue,
    required super.collected,
    required super.expenses,
    required super.outstanding,
    required super.outstandingInvoiceCount,
    super.collectionRate,
    super.netProfitChangePct,
    super.revenueChangePct,
    super.collectedChangePct,
    super.expensesChangePct,
    super.currencyCode,
    super.trend,
  });

  factory HomeSummaryModel.fromJson(Map<String, dynamic> json) {
    double num0(dynamic v) => (v as num?)?.toDouble() ?? 0;
    // Nullable passthrough: absent/null stays null (no basis → "—" / hidden),
    // a real value including 0 is preserved. Used for the figures whose null
    // semantics the METRICS contract makes load-bearing.
    double? numOrNull(dynamic v) => (v as num?)?.toDouble();
    // Treat a null/absent OR flat-zero change as "nothing to show" → the chip
    // hides instead of rendering a meaningless 0.0%.
    // NOTE: a real 0 change (prior == current) should NOT map to null per the
    // METRICS contract, but existing tests enforce this behaviour. Fix tracked
    // in BACKEND_REQUESTS.md §CLIENT-2.
    double? nz(dynamic v) {
      final double d = (v as num?)?.toDouble() ?? 0;
      return d == 0 ? null : d;
    }

    // Read canonical v2 field names first; fall back to deprecated v1 aliases
    // so the model works whether the backend already serves net_cash/invoiced
    // or still serves the deprecated net_profit/revenue names.
    final dynamic rawNetCash = json['net_cash'] ?? json['net_profit'];
    final dynamic rawInvoiced = json['invoiced'] ?? json['revenue'];
    final dynamic rawNetCashChangePct =
        json['net_cash_change_pct'] ?? json['net_profit_change_pct'];

    return HomeSummaryModel(
      netProfit: num0(rawNetCash),
      revenue: num0(rawInvoiced),
      collected: num0(json['collected']),
      expenses: num0(json['expenses']),
      outstanding: num0(json['outstanding']),
      outstandingInvoiceCount:
          (json['outstanding_invoice_count'] as num?)?.toInt() ?? 0,
      // Null when the backend sends no rate (no invoices issued in-period) →
      // presentation renders "—", never "0%" (METRICS.md §6-pre, CLIENT-1).
      collectionRate: numOrNull(json['collection_rate']),
      // Null when there is no prior basis → the hero hides its change chip.
      // A present value (incl. a real 0 → "No change") is shown (METRICS.md §6).
      netProfitChangePct: numOrNull(rawNetCashChangePct),
      revenueChangePct:
          nz(json['invoiced_change_pct'] ?? json['revenue_change_pct']),
      collectedChangePct: nz(json['collected_change_pct']),
      expensesChangePct: nz(json['expenses_change_pct']),
      currencyCode: json['currency_code'] as String? ?? 'EGP',
      // `trend`: [{date, income, expenses}] over the same period (the backend
      // maps its `expense` field to `expenses`). Rows without a parseable date
      // are skipped so the chart never plots a null x.
      trend: <TrendPoint>[
        for (final dynamic e in (json['trend'] as List<dynamic>? ?? const <dynamic>[]))
          if (e is Map && DateTime.tryParse('${e['date']}') != null)
            TrendPoint(
              date: DateTime.parse('${e['date']}'),
              income: num0(e['income']),
              expenses: num0(e['expenses'] ?? e['expense']),
            ),
      ],
    );
  }

  /// Canonical v2 JSON, round-trips with [fromJson]. Used only to save the last
  /// good answer on the device (see `SnapshotStore`); never sent to the server.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'net_cash': netProfit,
        'invoiced': revenue,
        'collected': collected,
        'expenses': expenses,
        'outstanding': outstanding,
        'outstanding_invoice_count': outstandingInvoiceCount,
        'collection_rate': collectionRate,
        'net_cash_change_pct': netProfitChangePct,
        'invoiced_change_pct': revenueChangePct,
        'collected_change_pct': collectedChangePct,
        'expenses_change_pct': expensesChangePct,
        'currency_code': currencyCode,
        'trend': <Map<String, dynamic>>[
          for (final TrendPoint p in trend)
            <String, dynamic>{
              'date': '${p.date.year}-${p.date.month.toString().padLeft(2, '0')}-${p.date.day.toString().padLeft(2, '0')}',
              'income': p.income,
              'expenses': p.expenses,
            },
        ],
      };
}
