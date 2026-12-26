import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/reports/domain/entities/decisions_report.dart';
import 'package:raqimo/features/reports/domain/month_comparison.dart';

CashFlowPoint _p(int y, int m, double moneyIn, double moneyOut) =>
    CashFlowPoint(month: DateTime(y, m), moneyIn: moneyIn, moneyOut: moneyOut, runningBalance: 0);

void main() {
  final DateTime today = DateTime(2027, 2, 10);

  test('six months across a new year, empty ones as zero, none before the first money', () {
    final List<CashFlowPoint> m =
        lastSixMonths(<CashFlowPoint>[_p(2026, 11, 100, 40), _p(2027, 1, 50, 80), _p(2026, 5, 9, 9)], today);
    expect(m.map((CashFlowPoint p) => (p.month.month, p.left)), <(int, double)>[(11, 60), (12, 0), (1, -30), (2, 0)]);
    expect(lastSixMonths(const <CashFlowPoint>[], today), isEmpty);
  });

  test('the best month is a finished one that left money', () {
    expect(
        bestMonth(<CashFlowPoint>[_p(2026, 12, 100, 40), _p(2027, 1, 90, 80), _p(2027, 2, 999, 0)], today)?.month.month,
        12);
    expect(bestMonth(<CashFlowPoint>[_p(2026, 12, 10, 40), _p(2027, 1, 0, 80)], today), isNull);
    expect(bestMonth(<CashFlowPoint>[_p(2027, 1, 90, 80), _p(2027, 2, 9, 0)], today), isNull);
  });
}
