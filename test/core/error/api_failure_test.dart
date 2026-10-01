import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/error/api_failure.dart';
import 'package:raqimo/core/error/error_messages.dart';
import 'package:raqimo/core/error/failures.dart';

void main() {
  group('failureFromApi', () {
    test('shows a business-rule message from the API to the user', () {
      final Failure f = failureFromApi(
          const BackendApiException(400, 'Free plan limit reached for this month.', code: 'free_plan_limit'));
      expect(mapFailureToMessage(f, fallback: 'x'), 'Free plan limit reached for this month.');
      expect((f as ServerFailure).code, 'free_plan_limit');
    });

    test('hides server errors behind the fallback', () {
      final Failure f = failureFromApi(const BackendApiException(500, 'Something went wrong on our side.'));
      expect(mapFailureToMessage(f, fallback: 'Could not save.'), 'Could not save.');
    });

    test('maps transport failures to a network failure', () {
      expect(failureFromApi(const BackendApiException(0, 'offline', isNetwork: true)), isA<NetworkFailure>());
    });

    test('maps 401 to an auth failure', () {
      expect(failureFromApi(const BackendApiException(401, 'expired')), isA<AuthFailure>());
    });
  });
}
