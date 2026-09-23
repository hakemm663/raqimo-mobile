import '../../../../core/api/backend_api_client.dart';
import '../../../../core/api/api_response.dart';
import '../models/customer_model.dart';
import '../models/customer_statement_model.dart';

abstract interface class CustomerRemoteDataSource {
  Future<List<CustomerModel>> getCustomers({String? search});
  Future<CustomerModel> getCustomer(String id);
  Future<CustomerStatementModel> getCustomerStatement(String id);
  Future<CustomerModel> createCustomer({
    required String name,
    String? nameAr,
    String? phone,
    String? email,
    String? company,
    String? address,
    String? taxNumber,
    String? currency,
    String? notes,
  });
  Future<CustomerModel> updateCustomer({
    required String id,
    String? name,
    String? nameAr,
    String? phone,
    String? email,
    String? company,
    String? address,
    String? taxNumber,
    String? currency,
    String? notes,
  });
  Future<void> deleteCustomer(String id);
}

class CustomerRemoteDataSourceImpl implements CustomerRemoteDataSource {
  const CustomerRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  @override
  Future<List<CustomerModel>> getCustomers({String? search}) async {
    final dynamic data = await _client.get(
      '/customers',
      query: {'search': search},
    );
    final List<dynamic> list =
        data is List ? data : (data['data'] as List<dynamic>? ?? []);
    return list
        .map((e) => CustomerModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<CustomerModel> getCustomer(String id) async {
    final dynamic data = await _client.get('/customers/$id');
    return CustomerModel.fromJson(unwrapObject(data));
  }

  @override
  Future<CustomerStatementModel> getCustomerStatement(String id) async {
    final dynamic data = await _client.get('/customers/$id/statement');
    return CustomerStatementModel.fromJson(unwrapObject(data));
  }

  @override
  Future<CustomerModel> createCustomer({
    required String name,
    String? nameAr,
    String? phone,
    String? email,
    String? company,
    String? address,
    String? taxNumber,
    String? currency,
    String? notes,
  }) async {
    final dynamic data = await _client.post('/customers', body: {
      'name': name,
      if (nameAr != null) 'nameAr': nameAr,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (company != null) 'company': company,
      if (address != null) 'address': address,
      if (taxNumber != null) 'taxNumber': taxNumber,
      if (currency != null) 'currency': currency,
      if (notes != null) 'notes': notes,
    });
    return CustomerModel.fromJson(unwrapObject(data));
  }

  @override
  Future<CustomerModel> updateCustomer({
    required String id,
    String? name,
    String? nameAr,
    String? phone,
    String? email,
    String? company,
    String? address,
    String? taxNumber,
    String? currency,
    String? notes,
  }) async {
    final dynamic data = await _client.patch('/customers/$id', body: {
      if (name != null) 'name': name,
      if (nameAr != null) 'nameAr': nameAr,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (company != null) 'company': company,
      if (address != null) 'address': address,
      if (taxNumber != null) 'taxNumber': taxNumber,
      if (currency != null) 'currency': currency,
      if (notes != null) 'notes': notes,
    });
    return CustomerModel.fromJson(unwrapObject(data));
  }

  @override
  Future<void> deleteCustomer(String id) async {
    await _client.delete('/customers/$id');
  }
}

