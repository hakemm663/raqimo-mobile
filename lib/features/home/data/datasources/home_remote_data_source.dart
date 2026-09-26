import '../../../../core/api/backend_api_client.dart';
import '../../../../core/api/api_response.dart';
import '../models/home_change_model.dart';

/// Fetches the period-over-period change percentages from the backend's
/// combined home-dashboard report. No from/to is sent, so the backend applies
/// its canonical default window (rolling 30 days) — the same window the
/// website's dashboard requests.
abstract interface class HomeRemoteDataSource {
  Future<HomeChangeModel> getChange();
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  const HomeRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  @override
  Future<HomeChangeModel> getChange() async {
    final dynamic data = await _client.get('/reports/home-dashboard');
    return HomeChangeModel.fromJson(unwrapObject(data));
  }
}
