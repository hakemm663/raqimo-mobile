import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/report_summary.dart';

abstract interface class ReportsRemoteDataSource {
  Future<ReportSummary> getSummary({required DateTime from, required DateTime to});
  Future<List<TrendDataPoint>> getSeries({required DateTime from, required DateTime to});
  Future<List<TopCustomer>> getTopCustomers({required DateTime from, required DateTime to});
  Future<List<ExpenseByCategory>> getExpensesByCategory({required DateTime from, required DateTime to});
  Future<List<AgingBucket>> getReceivablesAging();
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
    return ReportSummary(
      revenue: (json['revenue'] as num? ?? 0).toDouble(),
      expenses: (json['expenses'] as num? ?? 0).toDouble(),
      netProfit: (json['net_profit'] as num? ?? 0).toDouble(),
      collectionRate: (json['collection_rate'] as num? ?? 0).toDouble(),
      collected: (json['collected'] as num? ?? 0).toDouble(),
      outstanding: (json['outstanding'] as num? ?? 0).toDouble(),
    );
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
  Future<List<TopCustomer>> getTopCustomers(
      {required DateTime from, required DateTime to}) async {
    final dynamic data = await _client.get(
      '/reports/top-customers',
      query: {'from': _fmt(from), 'to': _fmt(to)},
    );
    final list = data is List ? data : (data['data'] as List<dynamic>? ?? []);
    return list
        .map((e) {
          final json = e as Map<String, dynamic>;
          return TopCustomer(
            customerId: json['customer_id'] as String? ?? '',
            name: json['name'] as String? ?? 'Unknown',
            total: (json['total'] as num? ?? 0).toDouble(),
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
          return ExpenseByCategory(
            category: json['category'] as String? ?? 'Other',
            total: (json['total'] as num? ?? 0).toDouble(),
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
          return AgingBucket(
            label: json['bucket'] as String? ?? json['label'] as String? ?? '',
            total: (json['total'] as num? ?? 0).toDouble(),
            count: (json['count'] as num? ?? 0).toInt(),
          );
        })
        .toList(growable: false);
  }
}
