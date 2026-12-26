import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/reports/domain/business_review.dart';
import 'package:raqimo/features/reports/domain/entities/decisions_report.dart';
import 'package:raqimo/features/reports/domain/entities/report_summary.dart';
import 'package:raqimo/features/reports/presentation/cubit/reports_state.dart';

ReportSummary _s({double collected = 0, double expenses = 0, double revenue = 0, double rate = 0, double owed = 0}) =>
    ReportSummary(
        revenue: revenue,
        expenses: expenses,
        netProfit: collected - expenses,
        collectionRate: rate,
        collected: collected,
        outstanding: owed);

Decision _to(String section, [String? id]) => Decision(
    code: 'x',
    severity: 'high',
    amount: 0,
    amountMeans: const LocalizedText('', ''),
    title: const LocalizedText('', ''),
    why: const LocalizedText('', ''),
    action: const LocalizedText('', ''),
    toSection: section,
    toId: id);

void main() {
  test('explains the period against the one before', () {
    final BusinessReview r = reviewBusiness(
      now: _s(collected: 1000, expenses: 250, revenue: 1200, rate: 83.4, owed: 200),
      before: _s(collected: 800, expenses: 500),
      costs: const <ExpenseByCategory>[
        ExpenseByCategory(category: 'Rent', total: 200),
        ExpenseByCategory(category: 'Fuel', total: 50),
      ],
    );
    expect(r.keptPercent, 75);
    expect((r.findings[0] as ReceivedChanged).percent, 25);
    expect((r.findings[1] as CostsChanged).percent, -50);
    expect(((r.findings[2] as BiggestCost).category, (r.findings[2] as BiggestCost).percent), ('Rent', 80));
    expect(((r.findings[3] as BillsPaid).percent, (r.findings[3] as BillsPaid).isGood), (83, true));
  });

  test('says nothing it does not know', () {
    final BusinessReview r = reviewBusiness(now: _s());
    expect(r.keptPercent, isNull);
    expect(r.findings, isEmpty);
    // Nothing before means no percentage, not "infinitely more".
    expect(reviewBusiness(now: _s(collected: 10), before: _s()).findings, isEmpty);
  });

  test('a running month is compared with the same days, also after a short month', () {
    final r = ReportsPeriod.month.previousRange(DateTime(2027, 3, 31));
    expect((r.from, r.to), (DateTime(2027, 2), DateTime(2027, 2, 28)));
    final q = ReportsPeriod.quarter.previousRange(DateTime(2027, 2, 10));
    expect((q.from, q.to), (DateTime(2026, 10), DateTime(2026, 11, 10)));
    final d = ReportsPeriod.d30.previousRange(DateTime(2027, 3, 31));
    expect(d.to.difference(d.from).inDays, 29);
  });

  test('every decision the server sends opens a page', () {
    for (final String section in <String>[
      'invoices',
      'new-invoice',
      'expenses',
      'products',
      'ops-inventory',
      'crm-leads'
    ]) {
      expect(decisionRoute(_to(section)), isNotNull, reason: section);
    }
    expect(decisionRoute(_to('products', 'p1')), '/products/p1');
  });
}
