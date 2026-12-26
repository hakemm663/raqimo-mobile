import '../../../../core/api/backend_api_client.dart';
import '../../../../core/api/api_response.dart';
import '../models/home_summary_model.dart';

/// Fetches the combined home-dashboard report — KPI amounts AND their
/// period-over-period change %s — in one call. No from/to is sent, so the
/// backend applies its canonical default window (the same one the website's
/// dashboard uses), keeping mobile and web identical.
abstract interface class HomeRemoteDataSource {
  /// [period] is one of month | 30d | quarter | ytd | all (backend default:
  /// month). A [from]/[to] custom range overrides [period] when both are set —
  /// used for the "today" tile (from == to == today).
  Future<HomeSummaryModel> getSummary({String period, DateTime? from, DateTime? to});
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  const HomeRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  static String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<HomeSummaryModel> getSummary({String period = 'month', DateTime? from, DateTime? to}) async {
    // Canonical v2 endpoint — returns net_cash, invoiced, and all *_change
    // fields with correct null semantics (null when no prior basis).
    // A custom from/to range (for the "today" view) overrides period.
    final dynamic data = await _client.get('/reports/home', query: <String, String?>{
      if (from != null && to != null) 'from': _fmt(from),
      if (from != null && to != null) 'to': _fmt(to),
      if (!(from != null && to != null)) 'period': period,
    });
    return HomeSummaryModel.fromJson(unwrapObject(data));
  }
}
