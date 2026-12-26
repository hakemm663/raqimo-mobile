import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/reports/domain/entities/report_summary.dart';
import 'package:raqimo/features/reports/domain/cost_groups.dart';

void main() {
  group('groupExpenses', () {
    final cats = List.generate(
      6,
      (i) => ExpenseByCategory(category: 'Cat${i + 1}', total: (6 - i) * 1000),
    );

    test('fewer than maxGroups: no Other row', () {
      final groups = groupExpenses(cats.sublist(0, 3));
      expect(groups.length, 3);
      expect(groups.any((g) => g.isOther), isFalse);
    });

    test('more than maxGroups: last row is Other', () {
      final groups = groupExpenses(cats, maxGroups: 4);
      expect(groups.length, 5); // 4 + Other
      expect(groups.last.isOther, isTrue);
      // Other = Cat5(2000) + Cat6(1000) = 3000
      expect(groups.last.amount, 3000);
    });

    test('empty list → empty result', () {
      expect(groupExpenses([]), isEmpty);
    });

    test('exactly maxGroups: no Other row', () {
      final groups = groupExpenses(cats.sublist(0, 4), maxGroups: 4);
      expect(groups.length, 4);
      expect(groups.any((g) => g.isOther), isFalse);
    });
  });

  group('safePercent', () {
    test('normal: 25 of 100 = 25%', () {
      expect(safePercent(25, 100), 25);
    });

    test('zero total → null, not 0%', () {
      expect(safePercent(0, 0), isNull);
    });

    test('zero total with non-zero part → null', () {
      expect(safePercent(50, 0), isNull);
    });

    test('negative total → null', () {
      expect(safePercent(10, -5), isNull);
    });

    test('part equals total → 100%', () {
      expect(safePercent(500, 500), 100);
    });

    test('part > total is clamped to 100%', () {
      expect(safePercent(120, 100), 100);
    });
  });
}
