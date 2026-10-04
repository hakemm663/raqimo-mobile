import '../../../../core/api/backend_api_client.dart';
import '../../../../core/api/api_response.dart';
import '../models/home_summary_model.dart';

/// Fetches the combined home-dashboard report — KPI amounts AND their
/// period-over-period change %s — in one call. No from/to is sent, so the
/// backend applies its canonical default window (the same one the website's
/// dashboard uses), keeping mobile and web identical.
abstract interface class HomeRemoteDataSource {
  Future<HomeSummaryModel> getSummary();
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  const HomeRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  @override
  Future<HomeSummaryModel> getSummary() async {
    // Canonical v2 endpoint — returns net_cash, invoiced, and all *_change
    // fields with correct null semantics (null when no prior basis).
    // /reports/home-dashboard (v1) is kept for backward compat only and must
    // NOT be used for new reads.
    final dynamic data = await _client.get('/reports/home');
    return HomeSummaryModel.fromJson(unwrapObject(data));
  }
}
