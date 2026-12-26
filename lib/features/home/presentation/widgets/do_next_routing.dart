/// Maps a backend "Do next" destination to an in-app route, and builds the full
/// location (with the backend's filter params as query). Pure + testable so the
/// one-test-per-destination contract lives next to the mapping.
///
/// The backend sends one of nine destinations: invoices, tasks, projects, crm,
/// followups, leads, attendance, orders, products. An unknown destination
/// returns null, and the row is hidden (never a dead tap).
library;

/// The app route for a destination, or null when no screen exists for it yet.
String? doNextRoute(String? destination) => switch (destination) {
      'invoices' => '/invoices',
      'tasks' => '/tasks',
      'projects' => '/projects',
      'attendance' => '/attendance',
      'products' => '/products',
      'orders' => '/orders',
      'crm' => '/deals',
      'followups' => '/follow-ups',
      'leads' => '/leads',
      _ => null,
    };

/// Full location including the backend filter params as a query string, or null
/// when the destination has no page. Keys are sorted for a stable result.
String? doNextLocation(String? destination, [Map<String, dynamic> params = const <String, dynamic>{}]) {
  final String? route = doNextRoute(destination);
  if (route == null) return null;
  if (params.isEmpty) return route;
  final List<String> keys = params.keys.toList()..sort();
  final String query = <String>[
    for (final String k in keys) '${Uri.encodeQueryComponent(k)}=${Uri.encodeQueryComponent('${params[k]}')}',
  ].join('&');
  return query.isEmpty ? route : '$route?$query';
}
