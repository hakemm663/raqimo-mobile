import '../../domain/entities/report_summary.dart';

/// Selectable reporting window. [from]/[to] are computed for API calls.
enum ReportsPeriod {
  thisMonth,
  lastMonth,
  last3Months,
  thisYear;

  String get label => switch (this) {
        ReportsPeriod.thisMonth => 'This month',
        ReportsPeriod.lastMonth => 'Last month',
        ReportsPeriod.last3Months => 'Last 3 months',
        ReportsPeriod.thisYear => 'This year',
      };

  ({DateTime from, DateTime to}) range([DateTime? now]) {
    final DateTime n = now ?? DateTime.now();
    return switch (this) {
      ReportsPeriod.thisMonth => (
          from: DateTime(n.year, n.month, 1),
          to: DateTime(n.year, n.month + 1, 0),
        ),
      ReportsPeriod.lastMonth => (
          from: DateTime(n.year, n.month - 1, 1),
          to: DateTime(n.year, n.month, 0),
        ),
      ReportsPeriod.last3Months => (
          from: DateTime(n.year, n.month - 2, 1),
          to: DateTime(n.year, n.month + 1, 0),
        ),
      ReportsPeriod.thisYear => (
          from: DateTime(n.year, 1, 1),
          to: DateTime(n.year, 12, 31),
        ),
    };
  }
}

sealed class ReportsState {
  const ReportsState();
}

class ReportsLoading extends ReportsState {
  const ReportsLoading(this.period);
  final ReportsPeriod period;
}

class ReportsLoaded extends ReportsState {
  const ReportsLoaded({
    required this.period,
    required this.summary,
    required this.series,
    required this.topCustomers,
    required this.expensesByCategory,
    required this.aging,
    this.currencyCode = 'EGP',
  });

  final ReportsPeriod period;
  final ReportSummary summary;
  final List<TrendDataPoint> series;
  final List<TopCustomer> topCustomers;
  final List<ExpenseByCategory> expensesByCategory;
  final List<AgingBucket> aging;
  final String currencyCode;
}

class ReportsError extends ReportsState {
  const ReportsError(this.message, this.period);
  final String message;
  final ReportsPeriod period;
}
