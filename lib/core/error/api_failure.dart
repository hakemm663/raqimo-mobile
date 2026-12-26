import '../api/backend_api_client.dart';
import 'failures.dart';

/// The one mapping from an API exception to a domain [Failure]. 4xx messages
/// are written by the backend for end users (internals never leak — see the
/// backend's db-error mapper), so they travel as [ServerFailure.userMessage].
Failure failureFromApi(BackendApiException e) {
  if (e.isNetwork) return NetworkFailure(debugMessage: e.message);
  if (e.code == BackendApiException.businessRequired) {
    return BusinessRequiredFailure(debugMessage: e.message);
  }
  if (e.statusCode == 401) return AuthFailure(debugMessage: e.message);
  final bool userFacing = e.statusCode >= 400 && e.statusCode < 500;
  return ServerFailure(debugMessage: e.message, userMessage: userFacing ? e.message : null, code: e.code);
}
