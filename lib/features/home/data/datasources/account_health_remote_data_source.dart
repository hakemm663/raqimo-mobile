import '../../../../core/api/backend_api_client.dart';
import '../../../../core/api/api_response.dart';
import '../models/account_readiness_model.dart';

/// Reads the onboarding-completeness signal. Business scope comes from the
/// `x-business-id` header the client already attaches, so there's no path
/// param.
abstract interface class AccountHealthRemoteDataSource {
  Future<AccountReadinessModel> getAccountHealth();
}

class AccountHealthRemoteDataSourceImpl
    implements AccountHealthRemoteDataSource {
  const AccountHealthRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  @override
  Future<AccountReadinessModel> getAccountHealth() async {
    final dynamic data = await _client.get('/notifications/account-health');
    return AccountReadinessModel.fromJson(unwrapObject(data));
  }
}
