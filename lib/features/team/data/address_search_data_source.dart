import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/entities/address_result.dart';

/// Looks up places by free text through OpenStreetMap Nominatim.
///
/// Privacy: only the typed text is sent. The User-Agent is a generic client
/// name with no personal data, as Nominatim's usage policy asks. No location is
/// read or sent here — this is a text search, not a reverse geocode.
class AddressSearchDataSource {
  AddressSearchDataSource([http.Client? client]) : _client = client ?? http.Client();
  final http.Client _client;

  static const String _host = 'nominatim.openstreetmap.org';
  static const Map<String, String> _headers = <String, String>{'User-Agent': 'raqimo-mobile'};

  Future<List<AddressResult>> search(String query) async {
    final String q = query.trim();
    if (q.isEmpty) return const <AddressResult>[];
    final Uri uri = Uri.https(_host, '/search', <String, String>{
      'format': 'jsonv2',
      'q': q,
      'limit': '6',
    });
    final http.Response res = await _client.get(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw Exception('Address search failed (${res.statusCode})');
    }
    final List<dynamic> rows = jsonDecode(res.body) as List<dynamic>;
    return rows
        .map((e) {
          final Map<String, dynamic> m = e as Map<String, dynamic>;
          final double? lat = double.tryParse(m['lat']?.toString() ?? '');
          final double? lng = double.tryParse(m['lon']?.toString() ?? '');
          final String label = m['display_name'] as String? ?? '';
          return (lat != null && lng != null && label.isNotEmpty)
              ? AddressResult(label: label, lat: lat, lng: lng)
              : null;
        })
        .whereType<AddressResult>()
        .toList();
  }
}
