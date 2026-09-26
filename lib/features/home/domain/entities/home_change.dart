/// The period-over-period change percentages from the backend
/// `GET /reports/home-dashboard` builder (reports.service.ts `pct()`), plus
/// the business default currency. Each pct is nullable: null means the
/// backend did not report a figure (so the UI hides the chip, exactly like
/// the web's `changeChip`, which renders nothing for undefined/null/NaN).
class HomeChange {
  final double? netProfitPct;
  final double? revenuePct;
  final double? collectedPct;
  final double? expensesPct;
  final String currencyCode;

  const HomeChange({
    this.netProfitPct,
    this.revenuePct,
    this.collectedPct,
    this.expensesPct,
    this.currencyCode = 'EGP',
  });

  static const HomeChange empty = HomeChange();
}
