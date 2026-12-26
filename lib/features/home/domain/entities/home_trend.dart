import 'home_summary.dart';

/// A running-total point: totals up to and including [date] — "where do I
/// stand", not "what happened on that one day". Both lines only ever rise.
class SoFarPoint {
  const SoFarPoint({required this.date, required this.incomeSoFar, required this.expensesSoFar});
  final DateTime date;
  final double incomeSoFar;
  final double expensesSoFar;

  /// The gap between the two lines at this point = cash kept so far.
  double get cashSoFar => incomeSoFar - expensesSoFar;
}

/// Running totals for the money chart. Ported from raqimo-web
/// (src/os/reports/model.ts → `soFar`): totals up to and including each point,
/// so the last point's income/expense equal the period's Received / Costs and
/// the final gap equals Cash left. Pure domain logic — unit-tested.
List<SoFarPoint> soFar(List<TrendPoint> bars) {
  double i = 0;
  double e = 0;
  return <SoFarPoint>[
    for (final TrendPoint b in bars)
      SoFarPoint(date: b.date, incomeSoFar: i += b.income, expensesSoFar: e += b.expenses),
  ];
}

/// The same trend, one point for each month. Empty months before the first
/// movement are left out; one in between stays, because nothing moved then.
List<TrendPoint> byMonth(List<TrendPoint> trend) {
  final Map<DateTime, TrendPoint> months = <DateTime, TrendPoint>{};
  for (final TrendPoint p in trend) {
    final DateTime m = DateTime(p.date.year, p.date.month);
    final TrendPoint? had = months[m];
    months[m] = TrendPoint(date: m, income: (had?.income ?? 0) + p.income, expenses: (had?.expenses ?? 0) + p.expenses);
  }
  return months.values.skipWhile((TrendPoint p) => p.income == 0 && p.expenses == 0).toList();
}
