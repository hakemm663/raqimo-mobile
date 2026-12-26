import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/home/domain/entities/smart_tip.dart';
import 'package:raqimo/features/home/domain/usecases/get_smart_tips.dart';
import 'package:raqimo/features/home/domain/entities/home_summary.dart';
import 'package:raqimo/features/reports/domain/entities/report_summary.dart';

HomeSummary _summary({
  double netProfit = 0,
  double revenue = 0,
  double collected = 0,
  double expenses = 0,
  double outstanding = 0,
  double collectionRate = 100,
  double netProfitChangePct = 0,
  double? expensesChangePct,
}) =>
    HomeSummary(
      netProfit: netProfit,
      revenue: revenue,
      collected: collected,
      expenses: expenses,
      outstanding: outstanding,
      outstandingInvoiceCount: 0,
      collectionRate: collectionRate,
      netProfitChangePct: netProfitChangePct,
      expensesChangePct: expensesChangePct,
    );

const GetSmartTips _tips = GetSmartTips();

void main() {
  test('empty input yields no tips (calm empty state)', () {
    expect(_tips(const SmartTipsInput()), isEmpty);
  });

  group('overdue tip', () {
    test('is generated from overdue buckets with count + summed amount', () {
      final List<SmartTip> tips = _tips(const SmartTipsInput(
        aging: <AgingBucket>[
          AgingBucket(label: 'not_due', total: 999, count: 9), // ignored
          AgingBucket(label: '1_30', total: 1000, count: 2),
          AgingBucket(label: '31_60', total: 500, count: 1),
        ],
      ));
      expect(tips, isNotEmpty);
      final SmartTip t = tips.first;
      expect(t.action, SmartTipAction.invoices);
      expect(t.messageEn, contains('3 invoices are overdue'));
      expect(t.messageEn, contains('EGP 1,500'));
      expect(t.tone, SmartTipTone.warning);
    });

    test('is urgent when there is a 90+ bucket', () {
      final List<SmartTip> tips = _tips(const SmartTipsInput(
        aging: <AgingBucket>[
          AgingBucket(label: '90_plus', total: 2000, count: 1),
        ],
      ));
      expect(tips.first.tone, SmartTipTone.urgent);
    });
  });

  test('top debtor tip picks the largest outstanding and carries its id', () {
    final List<SmartTip> tips = _tips(const SmartTipsInput(
      topCustomers: <TopCustomer>[
        TopCustomer(customerId: 'c1', name: 'Small', total: 100, outstanding: 100),
        TopCustomer(customerId: 'c2', name: 'Big', total: 900, outstanding: 900),
        TopCustomer(customerId: 'c3', name: 'Paid', total: 50, outstanding: 0),
      ],
    ));
    final SmartTip t = tips.firstWhere((x) => x.action == SmartTipAction.customers);
    expect(t.messageEn, contains('Big owes you'));
    expect(t.messageEn, contains('EGP 900'));
    expect(t.actionArg, 'c2');
  });

  group('low collection rate threshold (70%)', () {
    test('fires below threshold with the amount still to chase', () {
      final List<SmartTip> tips = _tips(SmartTipsInput(
        summary: _summary(revenue: 10000, collected: 6000, collectionRate: 60),
      ));
      final SmartTip t =
          tips.firstWhere((x) => x.action == SmartTipAction.invoices && x.messageEn.contains('collected'));
      expect(t.messageEn, contains('60%'));
      expect(t.messageEn, contains('EGP 4,000'));
    });

    test('does not fire at or above threshold', () {
      final List<SmartTip> tips = _tips(SmartTipsInput(
        summary: _summary(revenue: 10000, collected: 7000, collectionRate: 70),
      ));
      expect(tips.where((x) => x.messageEn.contains('collected')), isEmpty);
    });
  });

  group('burn rate', () {
    test('fires when burning, urgent with a short runway', () {
      final List<SmartTip> tips = _tips(const SmartTipsInput(
        monthlyPosition: MonthlyPosition(
          monthlyRevenue: 1000,
          monthlyExpenses: 3000,
          monthlyNet: -2000,
          burning: true,
          monthlyBurn: 2000,
          runwayMonths: 2,
          expectedInflow90d: 0,
        ),
      ));
      final SmartTip t = tips.firstWhere((x) => x.action == SmartTipAction.expenses);
      expect(t.tone, SmartTipTone.urgent);
      expect(t.messageEn, contains('EGP 2,000'));
      expect(t.messageEn, contains('2 months of runway'));
    });
  });

  group('spending-up tip', () {
    test('fires when expenses up >10% and NOT burning', () {
      final List<SmartTip> tips = _tips(SmartTipsInput(
        summary: _summary(expensesChangePct: 18),
      ));
      expect(tips.any((x) => x.messageEn.contains('spending is up 18%')), isTrue);
    });

    test('is suppressed when the burn-rate tip already covers spending', () {
      final List<SmartTip> tips = _tips(SmartTipsInput(
        summary: _summary(expensesChangePct: 18),
        monthlyPosition: const MonthlyPosition(
          monthlyRevenue: 1000,
          monthlyExpenses: 3000,
          monthlyNet: -2000,
          burning: true,
          monthlyBurn: 2000,
          runwayMonths: null,
          expectedInflow90d: 0,
        ),
      ));
      expect(tips.any((x) => x.messageEn.contains('spending is up')), isFalse);
    });
  });

  test('positive reinforcement when profitable', () {
    final List<SmartTip> tips = _tips(SmartTipsInput(
      summary: _summary(netProfit: 5000, netProfitChangePct: 12),
    ));
    final SmartTip t = tips.firstWhere((x) => x.tone == SmartTipTone.positive);
    expect(t.messageEn, contains('You kept EGP 5,000'));
    expect(t.messageEn, contains('up 12%'));
  });

  group('ranking + cap', () {
    test('caps at 3 and ranks urgent/impact above the positive filler', () {
      final List<SmartTip> tips = _tips(SmartTipsInput(
        summary: _summary(
          netProfit: 5000, // positive (weakest)
          revenue: 10000,
          collected: 4000,
          collectionRate: 40, // low collection
        ),
        aging: const <AgingBucket>[
          AgingBucket(label: '90_plus', total: 8000, count: 3), // urgent overdue
        ],
        topCustomers: const <TopCustomer>[
          TopCustomer(customerId: 'c2', name: 'Big', total: 900, outstanding: 900),
        ],
      ));
      expect(tips.length, 3);
      // Overdue (tier 5) ranks first; positive filler is dropped.
      expect(tips.first.action, SmartTipAction.invoices);
      expect(tips.first.tone, SmartTipTone.urgent);
      expect(tips.any((x) => x.tone == SmartTipTone.positive), isFalse);
    });
  });
}
