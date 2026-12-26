import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/plan.dart';
import '../../domain/entities/subscription.dart';
import '../models/billing_models.dart';

class BillingRemoteDataSource {
  const BillingRemoteDataSource(this._client);
  final BackendApiClient _client;

  Future<Map<String, dynamic>> _get(String path) async => unwrapObject(await _client.get(path));

  Future<List<Plan>> getPlans() async =>
      unwrapList(await _client.get('/billing/plans')).cast<Map<String, dynamic>>().map(planFromJson).toList();

  Future<Subscription> getSubscription() async => subscriptionFromJson(await _get('/billing/access'));
  Future<PlanUse> getAiUse() async => aiUseFromJson(await _get('/ai/hub'));
  Future<int> getWhatsAppMessages() async => whatsAppMessagesFromJson(await _get('/social/usage'));

  Future<Checkout> checkout(String planId) async {
    final Map<String, dynamic> j =
        unwrapObject(await _client.post('/billing/checkout', body: <String, dynamic>{'plan': planId}));
    return (url: j['checkoutUrl'] as String, orderId: j['merchantOrderId'] as String);
  }

  Future<CheckoutStatus> checkoutStatus(String orderId) async =>
      switch ((await _get('/billing/checkout/$orderId'))['status']) {
        'paid' => CheckoutStatus.paid,
        'failed' => CheckoutStatus.failed,
        _ => CheckoutStatus.pending,
      };

  Future<void> cancel() => _client.post('/billing/cancel');
}
