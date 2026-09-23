import '../../../../core/api/backend_api_client.dart';
import '../../../../core/api/api_response.dart';
import '../models/plan_model.dart';
import '../models/subscription_model.dart';

abstract interface class BillingRemoteDataSource {
  Future<List<PlanModel>> getPlans();
  Future<SubscriptionModel> getSubscription();
  Future<String> checkout(String planId);
  Future<void> cancel();
}

class BillingRemoteDataSourceImpl implements BillingRemoteDataSource {
  const BillingRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  @override
  Future<List<PlanModel>> getPlans() async {
    final dynamic data = await _client.get('/billing/plans');
    final List<dynamic> list =
        data is List ? data : (data['data'] as List<dynamic>? ?? <dynamic>[]);
    return list
        .map((e) => PlanModel.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<SubscriptionModel> getSubscription() async {
    final dynamic data = await _client.get('/billing/subscription');
    return SubscriptionModel.fromJson(unwrapObject(data));
  }

  @override
  Future<String> checkout(String planId) async {
    final dynamic data =
        await _client.post('/billing/checkout', body: {'plan': planId});
    final Map<String, dynamic> json = data as Map<String, dynamic>;
    return (json['checkoutUrl'] ?? json['checkout_url'] ?? json['url'])
        as String;
  }

  @override
  Future<void> cancel() async {
    await _client.post('/billing/cancel');
  }
}
