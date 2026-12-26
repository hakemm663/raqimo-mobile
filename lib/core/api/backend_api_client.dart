import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../cache/snapshot_store.dart';

/// Thin typed client over the Raqimo NestJS API.
///
/// Responsibilities kept here (the data layer boundary — see CLAUDE.md §3/§5):
///  - attach the Supabase session JWT + `x-business-id` on every call;
///  - retry once on `401` after a single, coalesced token refresh, and sign the
///    user out if the
///    session is truly dead (the router listens to `onAuthStateChange` and
///    redirects to sign-in);
///  - map transport failures (offline / timeout) and backend error envelopes
///    to a single typed [BackendApiException] with a user-friendly message.
///
/// Response-envelope unwrapping (`{ data, pagination }`) is intentionally NOT
/// done here — each data source already unwraps `data['data']` at its call
/// site, so this returns the raw decoded JSON.
class BackendApiClient {
  BackendApiClient({required this.businessIdProvider, this.snapshots});

  /// Where the answers of [_savedPaths] are kept for the next start.
  final SnapshotStore? snapshots;

  /// What the main screens open with. See `SavedCopyClient` for reading it.
  static const Set<String> _savedPaths = <String>{
    '/workspace/context',
    '/workspace/today',
    '/invoices',
    '/work/tasks',
    '/deliveries',
  };

  static String savedKey(String path, Map<String, String?>? query) =>
      'get$path?${<String>[for (final MapEntry<String, String?> e in (query ?? const <String, String?>{}).entries) if (e.value != null) '${e.key}=${e.value}'].join('&')}';

  /// Returns the active business id, or an empty string before one is resolved
  /// (e.g. during bootstrap / non-business-scoped calls like `/me`).
  final String Function() businessIdProvider;

  static const String _base = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'https://api.raqmio.com/api/v1',
  );

  static const Duration _timeout = Duration(seconds: 20);

  /// Account-level endpoints: the only ones the backend serves without its
  /// business-scope guard. Everything else needs `x-business-id`.
  static const List<String> _unscoped = <String>['/me', '/businesses', '/billing/plans'];

  static bool requiresBusiness(String path) =>
      !_unscoped.any((String p) => path == p || path.startsWith('$p/'));

  SupabaseClient get _sb => Supabase.instance.client;

  /// Shared in-flight refresh so parallel requests (e.g. a dashboard firing
  /// several calls via `Future.wait`) can't each rotate the refresh token at
  /// once — that stampede can invalidate the session mid-flight.
  Future<bool>? _inflightRefresh;

  Future<dynamic> get(String path, {Map<String, String?>? query}) async {
    // Taken before the request: the business may be switched while it runs.
    final SnapshotScope? scope = snapshots?.scope;
    final dynamic json = await _send(() async => http.get(_uri(path, query), headers: _headers(path)));
    if (scope != null && _savedPaths.contains(path)) {
      unawaited(snapshots!.write(savedKey(path, query), json, scope: scope));
    }
    return json;
  }

  /// Streamed POST: returns raw UTF-8 text chunks from the SSE response.
  ///
  /// Same auth and business-header rules as [post]. On a 401 it refreshes once
  /// and retries. Throws [BackendApiException] on transport / HTTP errors.
  Stream<String> postStream(String path, {Object? body}) async* {
    final Map<String, String> headers = _headers(path);
    final http.Client client = http.Client();
    try {
      http.StreamedResponse streamed;
      final http.Request req = http.Request('POST', _uri(path))
        ..headers.addAll(headers)
        ..body = body != null ? jsonEncode(body) : '';
      try {
        streamed = await client.send(req).timeout(_timeout);
      } on TimeoutException {
        throw const BackendApiException(
            0, 'The request timed out. Check your connection and try again.',
            isNetwork: true);
      } on SocketException {
        throw const BackendApiException(
            0, "You're offline. Check your connection and try again.",
            isNetwork: true);
      } on http.ClientException {
        throw const BackendApiException(
            0, "Couldn't reach the server. Please try again.",
            isNetwork: true);
      }

      if (streamed.statusCode == 401) {
        await streamed.stream.drain<void>();
        final bool refreshed = await _tryRefresh();
        if (refreshed) {
          final http.Request retry = http.Request('POST', _uri(path))
            ..headers.addAll(_headers(path))
            ..body = body != null ? jsonEncode(body) : '';
          streamed = await client.send(retry);
        }
        if (streamed.statusCode == 401) {
          await streamed.stream.drain<void>();
          try { await _sb.auth.signOut(); } catch (_) {}
          throw const BackendApiException(
              401, 'Your session has expired. Please sign in again.');
        }
      }

      if (streamed.statusCode >= 400) {
        final String errBody = await streamed.stream.bytesToString();
        _parse(http.Response(errBody, streamed.statusCode)); // always throws
        return;
      }

      await for (final String chunk
          in streamed.stream.transform(const Utf8Decoder(allowMalformed: true))) {
        yield chunk;
      }
    } finally {
      client.close();
    }
  }

  Future<dynamic> post(String path, {Object? body}) => _send(() async => http.post(
        _uri(path),
        headers: _headers(path),
        body: body != null ? jsonEncode(body) : null,
      ));

  Future<dynamic> patch(String path, {Object? body}) => _send(() async => http.patch(
        _uri(path),
        headers: _headers(path),
        body: body != null ? jsonEncode(body) : null,
      ));

  Future<dynamic> put(String path, {Object? body}) => _send(() async => http.put(
        _uri(path),
        headers: _headers(path),
        body: body != null ? jsonEncode(body) : null,
      ));

  Future<dynamic> delete(String path, {Object? body}) => _send(() async => http.delete(
        _uri(path),
        headers: _headers(path),
        body: body != null ? jsonEncode(body) : null,
      ));

  /// Every row of a paginated list endpoint (`{ data, pagination: { total } }`),
  /// fetched 100 at a time — list endpoints default to 25 rows, which would
  /// silently hide older invoices/customers/expenses. Capped at [max].
  Future<List<dynamic>> getAll(String path, {Map<String, String?>? query, int max = 2000}) async {
    final List<dynamic> out = <dynamic>[];
    int offset = 0;
    while (true) {
      final dynamic page = await get(path, query: <String, String?>{...?query, 'limit': '100', 'offset': '$offset'});
      final List<dynamic> rows = page is List ? page : (page is Map && page['data'] is List ? page['data'] as List<dynamic> : const <dynamic>[]);
      out.addAll(rows);
      final dynamic pagination = page is Map ? page['pagination'] : null;
      final int total = pagination is Map ? ((pagination['total'] as num?)?.toInt() ?? out.length) : out.length;
      offset += rows.length;
      if (rows.isEmpty || offset >= total || out.length >= max) break;
    }
    return out;
  }

  /// Raw bytes (e.g. the invoice PDF). Same auth, refresh and error mapping as
  /// the JSON calls; errors still arrive as the JSON error envelope.
  Future<List<int>> getBytes(String path) async {
    http.Response res = await _run(() async => http.get(_uri(path), headers: _headers(path)));
    if (res.statusCode == 401 && await _tryRefresh()) {
      res = await _run(() async => http.get(_uri(path), headers: _headers(path)));
    }
    if (res.statusCode >= 400) return _parse(res) as List<int>; // throws
    return res.bodyBytes;
  }

  Uri _uri(String path, [Map<String, String?>? query]) {
    final Uri uri = Uri.parse('$_base$path');
    if (query == null) return uri;
    final Map<String, String> qp = <String, String>{};
    query.forEach((String k, String? v) {
      if (v != null) qp[k] = v;
    });
    return qp.isEmpty ? uri : uri.replace(queryParameters: qp);
  }

  /// Builds headers from the current session token. `supabase_flutter`
  /// auto-refreshes the session in the background, so the token is normally
  /// fresh; a stale/rotated token is handled by the single 401 refresh+retry
  /// in [_send].
  Map<String, String> _headers(String path) {
    final String businessId = businessIdProvider();
    if (businessId.isEmpty && requiresBusiness(path)) {
      throw const BackendApiException(
        400,
        'Your business is not ready yet. Please try again.',
        code: BackendApiException.businessRequired,
      );
    }
    final String token = _sb.auth.currentSession?.accessToken ?? '';
    return <String, String>{
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      if (businessId.isNotEmpty) 'x-business-id': businessId,
      'Content-Type': 'application/json',
    };
  }

  Future<dynamic> _send(Future<http.Response> Function() run) async {
    http.Response res = await _run(run);

    if (res.statusCode == 401) {
      final bool refreshed = await _tryRefresh();
      if (refreshed) res = await _run(run);
      if (res.statusCode == 401) {
        // Session is truly invalid — sign out so AuthCubit -> router redirects.
        try {
          await _sb.auth.signOut();
        } catch (_) {}
        throw const BackendApiException(
          401,
          'Your session has expired. Please sign in again.',
        );
      }
    }
    return _parse(res);
  }

  Future<http.Response> _run(Future<http.Response> Function() run) async {
    try {
      return await run().timeout(_timeout);
    } on TimeoutException {
      throw const BackendApiException(
        0,
        'The request timed out. Check your connection and try again.',
        isNetwork: true,
      );
    } on SocketException {
      throw const BackendApiException(
        0,
        "You're offline. Check your connection and try again.",
        isNetwork: true,
      );
    } on http.ClientException {
      throw const BackendApiException(
        0,
        "Couldn't reach the server. Please try again.",
        isNetwork: true,
      );
    }
  }

  /// Refreshes the session, coalescing concurrent callers onto one refresh.
  Future<bool> _tryRefresh() {
    return _inflightRefresh ??= _doRefresh().whenComplete(() => _inflightRefresh = null);
  }

  Future<bool> _doRefresh() async {
    try {
      final AuthResponse r = await _sb.auth.refreshSession();
      return r.session != null;
    } catch (_) {
      return false;
    }
  }

  dynamic _parse(http.Response res) {
    final String body = res.body.isEmpty ? '{}' : res.body;
    final dynamic decoded;
    try {
      decoded = jsonDecode(body);
    } catch (_) {
      throw BackendApiException(res.statusCode, 'Unexpected response from the server.');
    }
    if (res.statusCode >= 400) {
      final String? code = decoded is Map ? decoded['code']?.toString() : null;
      throw BackendApiException(res.statusCode, _friendlyMessage(res.statusCode, decoded), code: code);
    }
    return decoded;
  }

  /// Backend error shape is `{ statusCode, error, message: string | string[] }`.
  String _friendlyMessage(int status, dynamic decoded) {
    if (decoded is Map && decoded['message'] != null) {
      final dynamic m = decoded['message'];
      if (m is List) return m.map((dynamic e) => e.toString()).join('\n');
      final String s = m.toString();
      if (s.isNotEmpty) return s;
    }
    if (status == 403) return "You don't have access to this.";
    if (status == 404) return 'Not found.';
    if (status == 429) return 'Too many requests. Please slow down and try again.';
    if (status >= 500) return 'Something went wrong on our side. Please try again.';
    return 'Request failed ($status).';
  }
}

class BackendApiException implements Exception {
  const BackendApiException(this.statusCode, this.message, {this.isNetwork = false, this.code});

  /// [code] of a business-scoped call attempted before a business is active.
  /// Raised on the device; the request is never sent.
  static const String businessRequired = 'business_required';

  final int statusCode;
  final String message;

  /// Stable machine code from the backend (e.g. `free_plan_limit`,
  /// `ai_daily_limit`, `too_many_requests`) — branch on this, not on text.
  final String? code;

  /// True when the failure was transport-level (offline / timeout / unreachable)
  /// rather than an HTTP error response — lets the UI show an offline state.
  final bool isNetwork;

  @override
  String toString() => 'BackendApiException($statusCode): $message';
}
