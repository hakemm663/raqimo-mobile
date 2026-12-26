import 'dart:async';

import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/ai_prefs.dart';
import '../../domain/entities/ai_stream_event.dart';
import '../../domain/repositories/ai_prefs_repository.dart';
import '../services/sse_parser.dart';

abstract interface class AiChatRemoteDataSource {
  Future<Map<String, dynamic>> ask({
    required String question,
    String? conversationId,
    List<Map<String, String>> history,
    String locale,
  });

  /// Returns parsed SSE events from `/ai/ask/stream`. Never emits null.
  Stream<AiStreamEvent> askStream({
    required String question,
    String? conversationId,
    List<Map<String, String>> history,
    String locale,
  });

  Future<void> confirm(String proposalId);
  Future<void> reject(String proposalId);
  Future<List<Map<String, dynamic>>> getAlerts();

  // ── Conversations ──────────────────────────────────────────────────────
  Future<List<dynamic>> getConversations();
  Future<Map<String, dynamic>> getConversation(String id);
  Future<void> renameConversation(String id, String title);
  Future<void> deleteConversation(String id);
}

class AiChatRemoteDataSourceImpl implements AiChatRemoteDataSource {
  const AiChatRemoteDataSourceImpl(this._client, this._prefs);
  final BackendApiClient _client;
  final AiPrefsRepository _prefs;

  /// The same body for both ways to ask.
  Map<String, dynamic> _body(String question, String? conversationId, List<Map<String, String>> history, String locale) {
    final AiPrefs p = _prefs.read();
    return <String, dynamic>{
      'question': question,
      'locale': locale == 'ar' ? 'ar' : 'en',
      'model': p.model.name,
      'effort': p.effort.name,
      'mode': p.mode.name,
      if (conversationId != null) 'conversationId': conversationId,
      if (history.isNotEmpty) 'history': history,
    };
  }

  @override
  Future<Map<String, dynamic>> ask({
    required String question,
    String? conversationId,
    List<Map<String, String>> history = const <Map<String, String>>[],
    String locale = 'en',
  }) async {
    final dynamic data = await _client.post('/ai/ask', body: _body(question, conversationId, history, locale));
    return data as Map<String, dynamic>;
  }

  @override
  Stream<AiStreamEvent> askStream({
    required String question,
    String? conversationId,
    List<Map<String, String>> history = const <Map<String, String>>[],
    String locale = 'en',
  }) {
    final Map<String, dynamic> body = _body(question, conversationId, history, locale);

    final StreamController<AiStreamEvent> controller = StreamController<AiStreamEvent>();

    final SseParser parser = SseParser(
      onComment: () {
        if (!controller.isClosed) controller.add(AiStreamAliveEvent());
      },
      onEvent: (SseEvent sse) {
        final AiStreamEvent? ev = fromSse(sse.event, sse.data);
        if (ev != null && !controller.isClosed) controller.add(ev);
      },
    );

    final StreamSubscription<String> source = _client.postStream('/ai/ask/stream', body: body).listen(
      (String chunk) => parser.push(chunk),
      onError: (Object err, StackTrace st) {
        if (!controller.isClosed) controller.addError(err, st);
        controller.close();
      },
      onDone: () {
        parser.end();
        if (!controller.isClosed) controller.close();
      },
    );

    // Stop, a new chat or leaving the page ends the request too.
    controller.onCancel = source.cancel;
    return controller.stream;
  }

  @override
  Future<void> confirm(String proposalId) async {
    await _client.post('/ai/confirm/$proposalId');
  }

  @override
  Future<void> reject(String proposalId) async {
    await _client.post('/ai/reject/$proposalId');
  }

  @override
  Future<List<Map<String, dynamic>>> getAlerts() async {
    final dynamic data = await _client.get('/ai/alerts');
    final List<dynamic> list =
        (data as Map<String, dynamic>)['alerts'] as List<dynamic>? ?? [];
    return list.map((dynamic e) => e as Map<String, dynamic>).toList();
  }

  @override
  Future<List<dynamic>> getConversations() async {
    final dynamic data = await _client.get('/ai/conversations', query: const <String, String?>{'limit': '100'});
    if (data is Map<String, dynamic> && data['conversations'] is List<dynamic>) {
      return data['conversations'] as List<dynamic>;
    }
    return const <dynamic>[];
  }

  @override
  Future<Map<String, dynamic>> getConversation(String id) async {
    final dynamic data = await _client.get('/ai/conversations/$id');
    return data as Map<String, dynamic>;
  }

  @override
  Future<void> renameConversation(String id, String title) async {
    await _client.patch('/ai/conversations/$id', body: {'title': title});
  }

  @override
  Future<void> deleteConversation(String id) async {
    await _client.delete('/ai/conversations/$id');
  }
}
