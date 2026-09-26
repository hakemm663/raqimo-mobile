import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/features/reports/data/datasources/reports_remote_data_source.dart';
import 'package:raqimo/features/reports/domain/entities/report_summary.dart';

/// Overrides only `get`; the parent's Supabase-touching code is never reached.
class _FakeClient extends BackendApiClient {
  _FakeClient(this.responses) : super(businessIdProvider: _emptyId);
  final Map<String, dynamic> responses;

  static String _emptyId() => '';

  String? lastPath;
  Map<String, String?>? lastQuery;

  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async {
    lastPath = path;
    lastQuery = query;
    return responses[path];
  }
}

void main() {
  group('getTopCustomers mapping', () {
    test('reads the RPC columns `invoiced` and `outstanding` (not `total`)',
        () async {
      final _FakeClient client = _FakeClient(<String, dynamic>{
        '/reports/top-customers': <dynamic>[
          <String, dynamic>{
            'customer_id': 'c1',
            'name': 'Acme',
            'invoiced': 5000,
            'outstanding': 1500,
          },
        ],
      });
      final ReportsRemoteDataSourceImpl ds = ReportsRemoteDataSourceImpl(client);

      final List<TopCustomer> result = await ds.getTopCustomers();

      expect(result.single.name, 'Acme');
      // Regression: the old code read `total`, which the RPC never returns,
      // so amounts were always 0.
      expect(result.single.total, 5000);
      expect(result.single.outstanding, 1500);
    });

    test('omits from/to query params when the period is null', () async {
      final _FakeClient client = _FakeClient(<String, dynamic>{
        '/reports/top-customers': <dynamic>[],
      });
      final ReportsRemoteDataSourceImpl ds = ReportsRemoteDataSourceImpl(client);

      await ds.getTopCustomers();

      expect(client.lastQuery, <String, String?>{'from': null, 'to': null});
    });
  });

  group('getReceivablesAging mapping', () {
    test('reads the RPC columns `amount` and `invoice_count`', () async {
      final _FakeClient client = _FakeClient(<String, dynamic>{
        '/reports/receivables-aging': <dynamic>[
          <String, dynamic>{
            'bucket': '1_30',
            'amount': 3200,
            'invoice_count': 2,
          },
        ],
      });
      final ReportsRemoteDataSourceImpl ds = ReportsRemoteDataSourceImpl(client);

      final List<AgingBucket> result = await ds.getReceivablesAging();

      expect(result.single.label, '1_30');
      // Regression: the old code read `total`/`count` → always 0.
      expect(result.single.total, 3200);
      expect(result.single.count, 2);
    });
  });

  group('getExpensesByCategory mapping', () {
    test('reads the RPC column `amount` (not `total`)', () async {
      final _FakeClient client = _FakeClient(<String, dynamic>{
        '/reports/expenses-by-category': <dynamic>[
          <String, dynamic>{'category': 'Rent', 'amount': 4200, 'share': 60},
        ],
      });
      final ReportsRemoteDataSourceImpl ds = ReportsRemoteDataSourceImpl(client);

      final List<ExpenseByCategory> result = await ds.getExpensesByCategory(
        from: DateTime(2026, 9, 1),
        to: DateTime(2026, 9, 30),
      );

      expect(result.single.category, 'Rent');
      // Regression: the old code read `total` → always 0.
      expect(result.single.total, 4200);
    });
  });

  group('getCashFlowForecast mapping', () {
    test('maps the cashflow_forecast JSON object', () async {
      final _FakeClient client = _FakeClient(<String, dynamic>{
        '/reports/cash-flow-forecast': <String, dynamic>{
          'expected_total': 18000,
          'from_installments': 7000,
          'from_open_invoices': 11000,
          'overdue_amount': 2500,
        },
      });
      final ReportsRemoteDataSourceImpl ds = ReportsRemoteDataSourceImpl(client);

      final CashFlowForecast f = await ds.getCashFlowForecast();

      expect(f.expectedTotal, 18000);
      expect(f.fromInstallments, 7000);
      expect(f.fromOpenInvoices, 11000);
      expect(f.overdueAmount, 2500);
    });
  });

  group('getMonthlyPosition mapping', () {
    test('maps the burn-rate JSON, including nullable runway', () async {
      final _FakeClient client = _FakeClient(<String, dynamic>{
        '/reports/burn-rate': <String, dynamic>{
          'monthly_revenue': 20000,
          'monthly_expenses': 24000,
          'monthly_net': -4000,
          'burning': true,
          'monthly_burn': 4000,
          'runway_months': null,
          'expected_inflow_90d': 15000,
          'currency': 'EGP',
        },
      });
      final ReportsRemoteDataSourceImpl ds = ReportsRemoteDataSourceImpl(client);

      final MonthlyPosition p = await ds.getMonthlyPosition();

      expect(p.monthlyRevenue, 20000);
      expect(p.monthlyExpenses, 24000);
      expect(p.monthlyNet, -4000);
      expect(p.burning, true);
      expect(p.monthlyBurn, 4000);
      expect(p.runwayMonths, isNull);
      expect(p.expectedInflow90d, 15000);
      expect(p.currencyCode, 'EGP');
    });
  });
}
