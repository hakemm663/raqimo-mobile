import '../../../../core/api/backend_api_client.dart';
import '../models/customer_model.dart';

abstract interface class CustomerRemoteDataSource {
  Future<List<CustomerModel>> getCustomers();
  Future<CustomerModel> createCustomer({
    required String name,
    String? phone,
    String? email,
  });
}

class CustomerRemoteDataSourceImpl implements CustomerRemoteDataSource {
  const CustomerRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  @override
  Future<List<CustomerModel>> getCustomers() async {
    final dynamic data = await _client.get('/customers');
    final List<dynamic> list =
        data is List ? data : (data['data'] as List<dynamic>? ?? []);
    return list
        .map((e) => CustomerModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<CustomerModel> createCustomer({
    required String name,
    String? phone,
    String? email,
  }) async {
    final dynamic data = await _client.post('/customers', body: {
      'name': name,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
    });
    return CustomerModel.fromJson(data as Map<String, dynamic>);
  }
}
