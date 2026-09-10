import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class BackendApiClient {
  BackendApiClient({required this.businessIdProvider});

  final String Function() businessIdProvider;

  static const String _base = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'http://localhost:3001/api/v1',
  );

  Map<String, String> get _headers => {
        'Authorization':
            'Bearer ${Supabase.instance.client.auth.currentSession?.accessToken ?? ''}',
        'x-business-id': businessIdProvider(),
        'Content-Type': 'application/json',
      };

  Future<dynamic> get(String path, {Map<String, String?>? query}) async {
    final uri = Uri.parse('$_base$path').replace(
      queryParameters: query?.entries
          .where((e) => e.value != null)
          .map((e) => MapEntry(e.key, e.value!))
          .fold<Map<String, String>>({}, (m, e) {
        m[e.key] = e.value;
        return m;
      }),
    );
    return _parse(await http.get(uri, headers: _headers));
  }

  Future<dynamic> post(String path, {Object? body}) async {
    final res = await http.post(
      Uri.parse('$_base$path'),
      headers: _headers,
      body: body != null ? jsonEncode(body) : null,
    );
    return _parse(res);
  }

  Future<dynamic> patch(String path, {Object? body}) async {
    final res = await http.patch(
      Uri.parse('$_base$path'),
      headers: _headers,
      body: body != null ? jsonEncode(body) : null,
    );
    return _parse(res);
  }

  Future<dynamic> delete(String path) async {
    return _parse(await http.delete(Uri.parse('$_base$path'), headers: _headers));
  }

  dynamic _parse(http.Response res) {
    final body = res.body.isEmpty ? '{}' : res.body;
    final decoded = jsonDecode(body);
    if (res.statusCode >= 400) {
      final message = (decoded is Map && decoded['message'] != null)
          ? decoded['message'].toString()
          : 'Request failed (${res.statusCode})';
      throw BackendApiException(res.statusCode, message);
    }
    return decoded;
  }
}

class BackendApiException implements Exception {
  const BackendApiException(this.statusCode, this.message);
  final int statusCode;
  final String message;
  @override
  String toString() => 'BackendApiException($statusCode): $message';
}
