import '../../../../core/api/backend_api_client.dart';
import '../../../../core/api/api_response.dart';
import '../../domain/entities/decisions_report.dart';
import '../../domain/entities/fiscal_settings.dart';
import '../../domain/entities/report_summary.dart';
import '../models/decisions_report_model.dart';

abstract interface class ReportsRemoteDataSource {
  Future<ReportSummary> getSummary({required DateTime from, required DateTime to});
  Future<List<TrendDataPoint>> getSeries({required DateTime from, required DateTime to});

  /// "What to do next" for the period (GET /reports/decisions?period=).
  /// [period] is one of: month | 30d | quarter | ytd | all.
  Future<DecisionsReport> getDecisions({String period});

  /// Money in vs money out per month (GET /reports/cash-flow). Null range =>
  /// the backend default window (year to date).
  Future<List<CashFlowPoint>> getCashFlow({DateTime? from, DateTime? to});

  /// Customers who owe the most, worst-first (GET /reports/top-debtors).
  Future<List<TopDebtor>> getTopDebtors({int limit});

  /// Null period => the backend default window (top customers = 90 days).
  Future<List<TopCustomer>> getTopCustomers({DateTime? from, DateTime? to});
  Future<List<ExpenseByCategory>> getExpensesByCategory({required DateTime from, required DateTime to});
  Future<List<AgingBucket>> getReceivablesAging();

  /// Expected money-in over the next [days] (backend default 90).
  Future<CashFlowForecast> getCashFlowForecast({int days = 90});

  /// Monthly income-vs-spend position (burn-rate signal).
  Future<MonthlyPosition> getMonthlyPosition();

  Future<FiscalSettings> getFiscalSettings();
  Future<FiscalSettings> updateFiscalSettings(FiscalSettings settings);
}

class ReportsRemoteDataSourceImpl implements ReportsRemoteDataSource {
  const ReportsRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  static String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<ReportSummary> getSummary(
      {required DateTime from, required DateTime to}) async {
    final dynamic data = await _client.get(
      '/reports/summary',
      query: {'from': _fmt(from), 'to': _fmt(to)},
    );
    // The business_summary RPC may return a single object or a one-row list,
    // depending on how Postgres wraps it — accept either, and tolerate an
    // unexpected shape (scalar list / null) by falling back to zeros below.
    final Map<String, dynamic> json;
    if (data is List) {
      json = (data.isNotEmpty && data.first is Map)
          ? Map<String, dynamic>.from(data.first as Map)
          : <String, dynamic>{};
    } else if (data is Map) {
      json = Map<String, dynamic>.from(data);
    } else {
      json = <String, dynamic>{};
    }
    // Read canonical v2 field names first; fall back to deprecated v1 aliases.
    // invoiced (canonical) / revenue (deprecated alias).
    // net_cash (canonical) / net_profit (deprecated alias).
    // collection_rate: null when no invoices were issued in-period (see
    // METRICS.md §6-pre); currently stored as 0 pending entity/presentation
    // update (tracked in BACKEND_REQUESTS.md §CLIENT-1).
    return ReportSummary(
      revenue: ((json['invoiced'] ?? json['revenue']) as num? ?? 0).toDouble(),
      expenses: (json['expenses'] as num? ?? 0).toDouble(),
      netProfit: ((json['net_cash'] ?? json['net_profit']) as num? ?? 0).toDouble(),
      collectionRate: (json['collection_rate'] as num? ?? 0).toDouble(),
      collected: (json['collected'] as num? ?? 0).toDouble(),
      outstanding: (json['outstanding'] as num? ?? 0).toDouble(),
    );
  }

  @override
  Future<DecisionsReport> getDecisions({String period = 'month'}) async {
    final dynamic data = await _client.get(
      '/reports/decisions',
      query: <String, String?>{'period': period},
    );
    return DecisionsReportModel.fromJson(unwrapObject(data));
  }

  @override
  Future<List<TopDebtor>> getTopDebtors({int limit = 3}) async {
    final dynamic data = await _client.get('/reports/top-debtors', query: <String, String?>{'limit': limit.toString()});
    return unwrapList(data).map((dynamic e) {
      final Map<String, dynamic> m = (e as Map).cast<String, dynamic>();
      return TopDebtor(
        customerId: (m['customer_id'] ?? '') as String,
        name: (m['name'] ?? '') as String,
        outstanding: (m['outstanding'] as num? ?? 0).toDouble(),
        oldestOverdueDays: (m['oldest_overdue_days'] as num? ?? 0).toInt(),
        overdueCount: (m['overdue_count'] as num? ?? 0).toInt(),
      );
    }).toList(growable: false);
  }

  @override
  Future<List<CashFlowPoint>> getCashFlow({DateTime? from, DateTime? to}) async {
    final dynamic data = await _client.get(
      '/reports/cash-flow',
      query: <String, String?>{
        'from': from == null ? null : _fmt(from),
        'to': to == null ? null : _fmt(to),
      },
    );
    return unwrapList(data)
        .map((dynamic e) => DecisionsReportModel.cashFlowPoint((e as Map).cast<String, dynamic>()))
        .toList(growable: false);
  }

  @override
  Future<List<TrendDataPoint>> getSeries(
      {required DateTime from, required DateTime to}) async {
    final dynamic data = await _client.get(
      '/reports/series',
      query: {'from': _fmt(from), 'to': _fmt(to)},
    );
    final list = data is List ? data : (data['data'] as List<dynamic>? ?? []);
    return list
        .map((e) {
          final json = e as Map<String, dynamic>;
          return TrendDataPoint(
            date: DateTime.parse(json['day'] as String),
            income: (json['income'] as num? ?? 0).toDouble(),
            expense: (json['expense'] as num? ?? 0).toDouble(),
          );
        })
        .toList(growable: false);
  }

  @override
  Future<List<TopCustomer>> getTopCustomers({DateTime? from, DateTime? to}) async {
    final dynamic data = await _client.get(
      '/reports/top-customers',
      query: <String, String?>{
        'from': from == null ? null : _fmt(from),
        'to': to == null ? null : _fmt(to),
      },
    );
    final list = data is List ? data : (data['data'] as List<dynamic>? ?? []);
    return list
        .map((e) {
          final json = e as Map<String, dynamic>;
          // The `top_customers` RPC returns `invoiced` + `outstanding`; older
          // code read a non-existent `total`, which always parsed to 0.
          return TopCustomer(
            customerId: json['customer_id'] as String? ?? '',
            name: json['name'] as String? ?? 'Unknown',
            total: (json['invoiced'] as num? ?? json['total'] as num? ?? 0)
                .toDouble(),
            outstanding: (json['outstanding'] as num? ?? 0).toDouble(),
          );
        })
        .toList(growable: false);
  }

  @override
  Future<List<ExpenseByCategory>> getExpensesByCategory(
      {required DateTime from, required DateTime to}) async {
    final dynamic data = await _client.get(
      '/reports/expenses-by-category',
      query: {'from': _fmt(from), 'to': _fmt(to)},
    );
    final list = data is List ? data : (data['data'] as List<dynamic>? ?? []);
    return list
        .map((e) {
          final json = e as Map<String, dynamic>;
          // The `expenses_by_category` RPC returns `amount` (+ `share`);
          // older code read `total`, which the RPC never returns → always 0.
          return ExpenseByCategory(
            category: json['category'] as String? ?? 'Other',
            total: (json['amount'] as num? ?? json['total'] as num? ?? 0)
                .toDouble(),
          );
        })
        .toList(growable: false);
  }

  @override
  Future<List<AgingBucket>> getReceivablesAging() async {
    final dynamic data = await _client.get('/reports/receivables-aging');
    final list = data is List ? data : (data['data'] as List<dynamic>? ?? []);
    return list
        .map((e) {
          final json = e as Map<String, dynamic>;
          // The `receivables_aging` RPC returns `amount` + `invoice_count`;
          // older code read `total`/`count`, which always parsed to 0.
          return AgingBucket(
            label: json['bucket'] as String? ?? json['label'] as String? ?? '',
            total: (json['amount'] as num? ?? json['total'] as num? ?? 0)
                .toDouble(),
            count: (json['invoice_count'] as num? ?? json['count'] as num? ?? 0)
                .toInt(),
          );
        })
        .toList(growable: false);
  }

  @override
  Future<CashFlowForecast> getCashFlowForecast({int days = 90}) async {
    final dynamic data = await _client.get(
      '/reports/cash-flow-forecast',
      query: <String, String?>{'days': days.toString()},
    );
    final json = data is Map
        ? Map<String, dynamic>.from(data)
        : <String, dynamic>{};
    return CashFlowForecast(
      expectedTotal: (json['expected_total'] as num? ?? 0).toDouble(),
      fromInstallments: (json['from_installments'] as num? ?? 0).toDouble(),
      fromOpenInvoices: (json['from_open_invoices'] as num? ?? 0).toDouble(),
      overdueAmount: (json['overdue_amount'] as num? ?? 0).toDouble(),
    );
  }

  @override
  Future<MonthlyPosition> getMonthlyPosition() async {
    final dynamic data = await _client.get('/reports/burn-rate');
    final json = data is Map
        ? Map<String, dynamic>.from(data)
        : <String, dynamic>{};
    return MonthlyPosition(
      monthlyRevenue: (json['monthly_revenue'] as num? ?? 0).toDouble(),
      monthlyExpenses: (json['monthly_expenses'] as num? ?? 0).toDouble(),
      monthlyNet: (json['monthly_net'] as num? ?? 0).toDouble(),
      burning: json['burning'] as bool? ?? false,
      monthlyBurn: (json['monthly_burn'] as num? ?? 0).toDouble(),
      runwayMonths: (json['runway_months'] as num?)?.toDouble(),
      expectedInflow90d: (json['expected_inflow_90d'] as num? ?? 0).toDouble(),
      currencyCode: json['currency'] as String? ?? 'EGP',
    );
  }

  @override
  Future<FiscalSettings> getFiscalSettings() async {
    final dynamic data = await _client.get('/reports/fiscal-settings');
    final Map<String, dynamic> json =
        data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
    return FiscalSettings.fromJson(json);
  }

  @override
  Future<FiscalSettings> updateFiscalSettings(FiscalSettings settings) async {
    final dynamic data = await _client.put(
      '/reports/fiscal-settings',
      body: settings.toUpdatePayload(),
    );
    final Map<String, dynamic> json =
        data is Map ? data.cast<String, dynamic>() : settings.toUpdatePayload();
    // Backend may return the updated object or just {}; if empty, return
    // what we sent (optimistic).
    return json.containsKey('business_id') || json.containsKey('currency')
        ? FiscalSettings.fromJson(json)
        : settings;
  }
}
