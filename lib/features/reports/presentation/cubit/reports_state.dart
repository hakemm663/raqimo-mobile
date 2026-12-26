import '../../../home/domain/entities/home_summary.dart';
import '../../domain/entities/decisions_report.dart';
import '../../domain/entities/report_summary.dart';

/// Selectable reporting window, matching the web's four-tab control.
/// [apiPeriod] is the string the backend expects (month | 30d | quarter | ytd).
enum ReportsPeriod {
  month,
  d30,
  quarter,
  year;

  /// What the backend /reports/* endpoints expect as `period=`.
  String get apiPeriod => switch (this) {
        ReportsPeriod.month => 'month',
        ReportsPeriod.d30 => '30d',
        ReportsPeriod.quarter => 'quarter',
        ReportsPeriod.year => 'ytd',
      };

  /// The same number of days in the period before, up to the same point: half of this
  /// month is compared with half of last month, never with all of it.
  ({DateTime from, DateTime to}) previousRange([DateTime? now]) {
    final DateTime n = now ?? DateTime.now();
    DateTime back(int months) {
      final int lastDay = DateTime(n.year, n.month - months + 1, 0).day;
      return DateTime(n.year, n.month - months, n.day > lastDay ? lastDay : n.day);
    }

    return switch (this) {
      ReportsPeriod.month => (from: DateTime(n.year, n.month - 1), to: back(1)),
      ReportsPeriod.d30 => (
          from: DateTime(n.year, n.month, n.day - 59),
          to: DateTime(n.year, n.month, n.day - 30),
        ),
      ReportsPeriod.quarter => (from: DateTime(n.year, ((n.month - 1) ~/ 3) * 3 + 1 - 3), to: back(3)),
      ReportsPeriod.year => (from: DateTime(n.year - 1), to: back(12)),
    };
  }

  /// Date range for endpoints that take `from`/`to` params.
  ({DateTime from, DateTime to}) range([DateTime? now]) {
    final DateTime n = now ?? DateTime.now();
    return switch (this) {
      ReportsPeriod.month => (
          from: DateTime(n.year, n.month, 1),
          to: DateTime(n.year, n.month + 1, 0),
        ),
      ReportsPeriod.d30 => (
          from: n.subtract(const Duration(days: 29)),
          to: n,
        ),
      ReportsPeriod.quarter => () {
          final int q = ((n.month - 1) ~/ 3);
          final int qStart = q * 3 + 1;
          return (
            from: DateTime(n.year, qStart, 1),
            to: DateTime(n.year, qStart + 3, 0),
          );
        }(),
      ReportsPeriod.year => (
          from: DateTime(n.year, 1, 1),
          to: DateTime(n.year, 12, 31),
        ),
    };
  }
}

// ── Per-card success/failure ──────────────────────────────────────────────────

/// Carries either successful data or a load failure for one card section.
/// A [CardErr] never collapses to empty — the card shows "Could not load"
/// with a retry button, so a network error is never silent.
sealed class CardData<T> {
  const CardData();
}

/// Card data loaded successfully.
final class CardOk<T> extends CardData<T> {
  const CardOk(this.data);
  final T data;
}

/// Card data failed to load; the card must show its own retry.
final class CardErr<T> extends CardData<T> {
  const CardErr();
}

// ── Page states ───────────────────────────────────────────────────────────────

sealed class ReportsState {
  const ReportsState(this.period);
  final ReportsPeriod period;
}

class ReportsLoading extends ReportsState {
  const ReportsLoading(super.period);
}

class ReportsLoaded extends ReportsState {
  const ReportsLoaded({
    required ReportsPeriod period,
    required this.summary,
    this.previousSummary,
    required this.monthsResult,
    required this.topCustomersResult,
    required this.expensesResult,
    required this.moneyResult,
    required this.topDebtorsResult,
    required this.decisionsResult,
    this.currencyCode = 'EGP',
    this.refreshing = false,
  }) : super(period);

  /// True while a new period is loading; the page dims what it still shows.
  final bool refreshing;

  final ReportSummary summary;

  /// The period before; null when it could not be loaded.
  final ReportSummary? previousSummary;
  final CardData<List<CashFlowPoint>> monthsResult;
  final CardData<List<TopCustomer>> topCustomersResult;
  final CardData<List<ExpenseByCategory>> expensesResult;

  /// The figures and the trend of this period, as on Home.
  final CardData<HomeSummary> moneyResult;
  final CardData<List<TopDebtor>> topDebtorsResult;

  /// Null decisions = endpoint failed; card shows its own retry.
  final CardData<DecisionsReport> decisionsResult;

  final String currencyCode;

  ReportsLoaded copyWith({
    ReportsPeriod? period,
    bool? refreshing,
  }) =>
      ReportsLoaded(
        period: period ?? this.period,
        summary: summary,
        previousSummary: previousSummary,
        monthsResult: monthsResult,
        topCustomersResult: topCustomersResult,
        expensesResult: expensesResult,
        moneyResult: moneyResult,
        topDebtorsResult: topDebtorsResult,
        decisionsResult: decisionsResult,
        currencyCode: currencyCode,
        refreshing: refreshing ?? this.refreshing,
      );
}

class ReportsError extends ReportsState {
  const ReportsError(this.message, super.period);
  final String message;
}
