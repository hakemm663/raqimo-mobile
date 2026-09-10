/// A single point on the income-vs-expenses trend line.
class TrendPoint {
  final DateTime date;
  final double income;
  final double expenses;
  const TrendPoint({required this.date, required this.income, required this.expenses});
}

/// Everything the Dashboard/Home screen needs, matching the mockup:
/// net profit, revenue/collected/expenses/outstanding stat cards, and the
/// income-vs-expenses trend for the selected period.
class DashboardSummary {
  final double netProfit;
  final double netProfitChangePct;
  final double revenue;
  final double revenueChangePct;
  final double collected;
  final double collectedChangePct;
  final double expenses;
  final double expensesChangePct;
  final double outstanding;
  final int outstandingInvoiceCount;
  final List<TrendPoint> trend;
  final String currencyCode;

  const DashboardSummary({
    required this.netProfit,
    required this.netProfitChangePct,
    required this.revenue,
    required this.revenueChangePct,
    required this.collected,
    required this.collectedChangePct,
    required this.expenses,
    required this.expensesChangePct,
    required this.outstanding,
    required this.outstandingInvoiceCount,
    required this.trend,
    this.currencyCode = 'EGP',
  });
}
