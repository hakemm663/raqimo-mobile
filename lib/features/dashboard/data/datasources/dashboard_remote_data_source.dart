import '../../../../core/api/backend_api_client.dart';
import '../../../../core/api/api_response.dart';
import '../models/dashboard_summary_model.dart';

abstract interface class DashboardRemoteDataSource {
  Future<DashboardSummaryModel> getSummary({
    required DateTime periodStart,
    required DateTime periodEnd,
  });
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  const DashboardRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  @override
  Future<DashboardSummaryModel> getSummary({
    required DateTime periodStart,
    required DateTime periodEnd,
  }) async {
    String fmt(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

    final dynamic data = await _client.get(
      '/reports/home-dashboard',
      query: {
        'from': fmt(periodStart),
        'to': fmt(periodEnd),
      },
    );
    return DashboardSummaryModel.fromJson(unwrapObject(data));
  }
}
