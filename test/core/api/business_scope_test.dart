import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/api/backend_api_client.dart';

void main() {
  // Reproduces "No business selected": scoped calls used to go out without
  // `x-business-id` whenever the business was not resolved yet.
  test('a scoped call without a business is refused before it is sent', () {
    final BackendApiClient client =
        BackendApiClient(businessIdProvider: () => '');
    expect(
      client.get('/invoices'),
      throwsA(isA<BackendApiException>().having(
          (BackendApiException e) => e.code,
          'code',
          BackendApiException.businessRequired)),
    );
  });

  test('only account-level paths may be called without a business', () {
    for (final String p in <String>[
      '/me',
      '/me/deletion',
      '/businesses',
      '/billing/plans'
    ]) {
      expect(BackendApiClient.requiresBusiness(p), isFalse, reason: p);
    }
    for (final String p in <String>[
      '/invoices',
      '/billing/checkout',
      '/workspace/context',
      '/menu'
    ]) {
      expect(BackendApiClient.requiresBusiness(p), isTrue, reason: p);
    }
  });
}
