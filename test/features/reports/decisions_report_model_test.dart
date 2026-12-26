import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/reports/data/models/decisions_report_model.dart';
import 'package:raqimo/features/reports/domain/entities/decisions_report.dart';

void main() {
  test('parses decisions with bilingual copy, products, next90 and prev costs', () {
    final DecisionsReport r = DecisionsReportModel.fromJson(<String, dynamic>{
      'period': <String, dynamic>{'from': '2026-12-01', 'to': '2026-12-31'},
      'currency': 'EGP',
      'decisions': <dynamic>[
        <String, dynamic>{
          'code': 'collect_overdue',
          'severity': 'high',
          'amount': 1500,
          'amountMeans': <String, dynamic>{'en': 'you can collect', 'ar': 'يمكنك تحصيلها'},
          'title': <String, dynamic>{'en': 'Collect 1,500 that is late', 'ar': 'حصّل 1500'},
          'why': <String, dynamic>{'en': 'why-en', 'ar': 'why-ar'},
          'action': <String, dynamic>{'en': 'Send reminders', 'ar': 'أرسل تذكيرًا'},
          'to': <String, dynamic>{'section': 'invoices'},
        },
      ],
      'products': <dynamic>[
        <String, dynamic>{'name': 'Chair', 'revenue': 900, 'profit': 300, 'marginPct': 33.3, 'stock': 0},
      ],
      'next90': <String, dynamic>{'expected': 5000, 'costs': 9000},
      'previousCosts': <dynamic>[
        <String, dynamic>{'category': 'Rent', 'amount': 2000},
      ],
    });

    expect(r.currency, 'EGP');
    expect(r.hasDecisions, isTrue);
    final Decision d = r.decisions.single;
    expect(d.code, 'collect_overdue');
    expect(d.isUrgent, isTrue);
    expect(d.amount, 1500);
    expect(d.title.forLanguage('ar'), 'حصّل 1500');
    expect(d.title.forLanguage('en'), 'Collect 1,500 that is late');
    expect(d.toSection, 'invoices');
    expect(d.toId, isNull);
    expect(r.products.single.stock, 0);
    expect(r.next90!.expected, 5000);
    expect(r.previousCosts.single.category, 'Rent');
  });

  test('a product keeps its id, and an unknown profit stays unknown', () {
    final DecisionsReport r = DecisionsReportModel.fromJson(<String, dynamic>{
      'products': <dynamic>[
        <String, dynamic>{'id': 'p1', 'name': 'Chair', 'revenue': 900, 'profit': 0, 'marginPct': 0, 'stock': null},
        <String, dynamic>{
          'id': null,
          'name': 'website',
          'revenue': 30000,
          'profit': null,
          'marginPct': null,
          'stock': null
        },
      ],
    });
    expect((r.products[0].id, r.products[0].profit), ('p1', 0));
    expect((r.products[1].id, r.products[1].profit, r.products[1].marginPct), (null, null, null));
  });

  test('missing next90 -> null; empty decisions -> hasDecisions false', () {
    final DecisionsReport r = DecisionsReportModel.fromJson(<String, dynamic>{
      'currency': 'EGP',
      'decisions': <dynamic>[],
      'products': <dynamic>[],
      'next90': null,
      'previousCosts': <dynamic>[],
    });
    expect(r.hasDecisions, isFalse);
    expect(r.next90, isNull);
  });

  test('parses a cash-flow row', () {
    final CashFlowPoint p = DecisionsReportModel.cashFlowPoint(<String, dynamic>{
      'month': '2026-12-01',
      'money_in': 8000,
      'money_out': 5000,
      'running_balance': 3000,
    });
    expect(p.moneyIn, 8000);
    expect(p.moneyOut, 5000);
    expect(p.runningBalance, 3000);
    expect(p.month.year, 2026);
    expect(p.month.month, 12);
  });
}
