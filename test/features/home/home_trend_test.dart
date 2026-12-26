import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/home/domain/entities/home_summary.dart';
import 'package:raqimo/features/home/domain/entities/home_trend.dart';

void main() {
  group('soFar (running totals)', () {
    test('accumulates income and expenses so both lines only ever rise', () {
      final List<SoFarPoint> out = soFar(<TrendPoint>[
        TrendPoint(date: DateTime(2026, 12, 1), income: 10, expenses: 4),
        TrendPoint(date: DateTime(2026, 12, 2), income: 20, expenses: 6),
        TrendPoint(date: DateTime(2026, 12, 3), income: 5, expenses: 10),
      ]);

      expect(out.map((SoFarPoint p) => p.incomeSoFar).toList(), <double>[10, 30, 35]);
      expect(out.map((SoFarPoint p) => p.expensesSoFar).toList(), <double>[4, 10, 20]);
      for (int i = 1; i < out.length; i++) {
        expect(out[i].incomeSoFar, greaterThanOrEqualTo(out[i - 1].incomeSoFar));
        expect(out[i].expensesSoFar, greaterThanOrEqualTo(out[i - 1].expensesSoFar));
      }
    });

    test('the gap at the last point equals Cash left (received - costs)', () {
      // Received (income) totals 98,000; Costs (expenses) total 55,150.
      final List<TrendPoint> bars = <TrendPoint>[
        TrendPoint(date: DateTime(2026, 12, 1), income: 40000, expenses: 25000),
        TrendPoint(date: DateTime(2026, 12, 2), income: 58000, expenses: 30150),
      ];
      final List<SoFarPoint> out = soFar(bars);
      expect(out.last.incomeSoFar, 98000);
      expect(out.last.expensesSoFar, 55150);
      expect(out.last.cashSoFar, 42850); // Cash left
    });

    test('empty input yields no points', () {
      expect(soFar(const <TrendPoint>[]), isEmpty);
    });
  });

  test('byMonth adds days up and drops only the empty months at the start', () {
    final List<TrendPoint> out = byMonth(<TrendPoint>[
      TrendPoint(date: DateTime(2026, 9), income: 0, expenses: 0),
      TrendPoint(date: DateTime(2026, 10, 3), income: 10, expenses: 1),
      TrendPoint(date: DateTime(2026, 10, 9), income: 5, expenses: 0),
      TrendPoint(date: DateTime(2026, 11), income: 0, expenses: 0),
      TrendPoint(date: DateTime(2026, 12), income: 2, expenses: 3),
    ]);
    expect(out.map((TrendPoint p) => (p.date.month, p.income, p.expenses)).toList(),
        <(int, double, double)>[(10, 15, 1), (11, 0, 0), (12, 2, 3)]);
  });
}
