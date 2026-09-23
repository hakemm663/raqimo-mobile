import '../../../api/backend_api_client.dart';
import '../../domain/entities/business.dart';

abstract interface class BusinessRemoteDataSource {
  Future<List<BusinessSummary>> getBusinesses();
  Future<BusinessSummary> createBusiness({required String name});
}

class BusinessRemoteDataSourceImpl implements BusinessRemoteDataSource {
  const BusinessRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  @override
  Future<List<BusinessSummary>> getBusinesses() async {
    final dynamic data = await _client.get('/businesses');
    final List<dynamic> list = data is List
        ? data
        : (data is Map ? (data['data'] as List<dynamic>? ?? <dynamic>[]) : <dynamic>[]);
    return list
        .whereType<Map<String, dynamic>>()
        .map(BusinessSummary.fromJson)
        .toList(growable: false);
  }

  @override
  Future<BusinessSummary> createBusiness({required String name}) async {
    final dynamic data = await _client.post('/businesses', body: <String, dynamic>{'name': name});
    final dynamic obj = (data is Map && data['data'] != null) ? data['data'] : data;
    return BusinessSummary.fromJson(obj as Map<String, dynamic>);
  }
}
