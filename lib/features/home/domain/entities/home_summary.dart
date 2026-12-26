/// The KPI figures the Home screen shows.
///
/// AUTHORITATIVE source: `docs/METRICS.md` (supersedes all inline comments
/// and any legacy raqimo-web client-side derivation). Every figure is
/// computed in Postgres and served by `GET /reports/home` — the app is a
/// pass-through, no client-side arithmetic.
///
/// Field semantics (METRICS.md canonical names → entity field):
///   net_cash  → [netProfit]  (collected − expenses; can be negative)
///   invoiced  → [revenue]    (Σ invoice.total, status ∈ sent/partial/paid/overdue, anchored on issue_date)
///   collected → [collected]  (Σ payment.amount by paid_at, excludes void-invoice payments)
///   expenses  → [expenses]   (Σ expense.amount by spent_at)
///   outstanding → [outstanding] (point-in-time snapshot, open invoices as of period end)
///
/// NOTE: entity fields keep legacy names (netProfit, revenue) to avoid
/// cascading presentation breaks. Mobile-ux to rename when ready.
///
/// Null semantics (METRICS.md §0.5):
///   [collectionRate] is null when no invoices were issued in-period
///   (denominator = 0); currently stored as 0 pending presentation update
///   (see BACKEND_REQUESTS.md §CLIENT-1). Render null as "—", NEVER "0%".
///   [*ChangePct] fields are nullable: null → hide the chip, never show "0%".
class HomeSummary {
  final double netProfit;
  final double revenue;
  final double collected;
  final double expenses;
  final double outstanding;
  final int outstandingInvoiceCount;

  /// 0–100, capped by construction. **Null** when no invoices were issued in
  /// the period (denominator = 0) — render "—", NEVER "0%" (METRICS.md §6-pre).
  final double? collectionRate;

  /// Hero period-over-period change. **Null** when there is no prior basis
  /// (prior period = 0 / period = all) — the hero HIDES the chip rather than
  /// showing "No change". A present value, including a real `0`, is shown
  /// ("No change") (METRICS.md §6).
  final double? netProfitChangePct;

  /// Stat-card changes are nullable: null => the backend reported no figure,
  /// so the chip is HIDDEN (matching the web's `changeChip`). A present value,
  /// including 0, is shown.
  final double? revenueChangePct;
  final double? collectedChangePct;
  final double? expensesChangePct;

  final String currencyCode;

  /// Per-day (or per-month) money in/out over the SAME period as the figures
  /// above, straight from `GET /reports/home` (the `trend` array). Used to draw
  /// the running-total chart; empty when the backend sent none.
  final List<TrendPoint> trend;

  const HomeSummary({
    required this.netProfit,
    required this.revenue,
    required this.collected,
    required this.expenses,
    required this.outstanding,
    required this.outstandingInvoiceCount,
    this.collectionRate,
    this.netProfitChangePct,
    this.revenueChangePct,
    this.collectedChangePct,
    this.expensesChangePct,
    this.currencyCode = 'EGP',
    this.trend = const <TrendPoint>[],
  });
}

/// One point of the home money trend: what came in and went out on [date].
class TrendPoint {
  const TrendPoint({required this.date, required this.income, required this.expenses});
  final DateTime date;
  final double income;
  final double expenses;
}
