/// The KPI figures the Home screen shows.
///
/// IMPORTANT — source of truth: these AMOUNTS are computed exactly the way
/// the website's dashboard computes them (see raqimo-web
/// `src/context/AppContext.tsx` "Derived metrics"), from the invoice and
/// expense lists — NOT from the backend `home-dashboard` aggregate, which
/// uses a rolling-30-day window and a payments-based "collected". Matching
/// the web's client-side derivation is the only way mobile == web:
///   - [revenue]   = Σ invoice.total over all non-void invoices (accrual).
///   - [collected] = Σ invoice.total over PAID invoices (web counts a paid
///                   invoice's full total as collected, not payment rows).
///   - [expenses]  = Σ expense.amount over all expenses.
///   - [netProfit] = collected − expenses.
///   - [outstanding] = Σ invoice.total over sent/partial/overdue/cancelled.
///   - [collectionRate] = round(collected ÷ revenue × 100); ≤ 100 by
///     construction (paid invoices are a subset of all invoices), so it can
///     never read an impossible ">100% paid".
///
/// The change percentages are the backend's period-over-period figures
/// (rolling 30 days vs the prior 30), the same ones the web dashboard shows;
/// they are nullable so the UI hides the chip when the backend reports none.
class HomeSummary {
  final double netProfit;
  final double revenue;
  final double collected;
  final double expenses;
  final double outstanding;
  final int outstandingInvoiceCount;

  /// 0–100, capped by construction. Never exceeds 100.
  final double collectionRate;

  /// Hero change (kept non-null; the hero always renders a "vs last month"
  /// line — 0 means no change).
  final double netProfitChangePct;

  /// Stat-card changes are nullable: null => the backend reported no figure,
  /// so the chip is HIDDEN (matching the web's `changeChip`). A present value,
  /// including 0, is shown.
  final double? revenueChangePct;
  final double? collectedChangePct;
  final double? expensesChangePct;

  final String currencyCode;

  const HomeSummary({
    required this.netProfit,
    required this.revenue,
    required this.collected,
    required this.expenses,
    required this.outstanding,
    required this.outstandingInvoiceCount,
    required this.collectionRate,
    this.netProfitChangePct = 0,
    this.revenueChangePct,
    this.collectedChangePct,
    this.expensesChangePct,
    this.currencyCode = 'EGP',
  });
}
