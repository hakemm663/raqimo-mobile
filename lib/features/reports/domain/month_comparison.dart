import 'entities/decisions_report.dart';

/// Six months ending with the one of [today], oldest first. A month without money is
/// zero; months before the first money are left out, the business was not there yet.
List<CashFlowPoint> lastSixMonths(List<CashFlowPoint> points, DateTime today) {
  final List<CashFlowPoint> months = <CashFlowPoint>[
    for (int back = 5; back >= 0; back--) _month(points, DateTime(today.year, today.month - back)),
  ];
  final int first = months.indexWhere((CashFlowPoint m) => m.moneyIn > 0 || m.moneyOut > 0);
  return first < 0 ? const <CashFlowPoint>[] : months.sublist(first);
}

/// The month that left the most money, or null when there is nothing to compare or
/// no month left anything. The running month is not finished, so it does not count.
CashFlowPoint? bestMonth(List<CashFlowPoint> months, DateTime today) {
  final List<CashFlowPoint> finished = months
      .where((CashFlowPoint m) => m.month.isBefore(DateTime(today.year, today.month)))
      .toList();
  if (finished.length < 2) return null;
  final CashFlowPoint best = finished.reduce((CashFlowPoint a, CashFlowPoint b) => b.left > a.left ? b : a);
  return best.left > 0 ? best : null;
}

CashFlowPoint _month(List<CashFlowPoint> points, DateTime month) => points.firstWhere(
      (CashFlowPoint p) => p.month.year == month.year && p.month.month == month.month,
      orElse: () => CashFlowPoint(month: month, moneyIn: 0, moneyOut: 0, runningBalance: 0),
    );
