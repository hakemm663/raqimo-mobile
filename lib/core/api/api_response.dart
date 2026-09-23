import 'backend_api_client.dart';

/// Reads the backend's `{ data, pagination }` envelope tolerantly, accepting
/// either a wrapped payload or a bare value. Kept in one place (CLAUDE.md §2)
/// so every data source unwraps responses the same way instead of assuming a
/// fixed shape.
List<dynamic> unwrapList(dynamic decoded) {
  if (decoded is List) return decoded;
  if (decoded is Map && decoded['data'] is List) return decoded['data'] as List<dynamic>;
  return const <dynamic>[];
}

/// Unwraps a single-resource response. Returns `data['data']` when the payload
/// is wrapped in an object envelope, otherwise the object itself.
Map<String, dynamic> unwrapObject(dynamic decoded) {
  if (decoded is Map) {
    final dynamic inner = decoded['data'];
    if (inner is Map) return Map<String, dynamic>.from(inner);
    return Map<String, dynamic>.from(decoded);
  }
  throw const BackendApiException(0, 'Unexpected response shape from the server.');
}
