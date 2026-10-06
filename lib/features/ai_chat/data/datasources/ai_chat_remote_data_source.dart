import '../../../../core/api/backend_api_client.dart';

abstract interface class AiChatRemoteDataSource {
  Future<Map<String, dynamic>> ask({
    required String question,
    String? conversationId,
    List<Map<String, String>> history,
    String locale,
  });
  Future<void> confirm(String proposalId);
  Future<void> reject(String proposalId);
  Future<List<Map<String, dynamic>>> getAlerts();
}

class AiChatRemoteDataSourceImpl implements AiChatRemoteDataSource {
  const AiChatRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  @override
  Future<Map<String, dynamic>> ask({
    required String question,
    String? conversationId,
    List<Map<String, String>> history = const <Map<String, String>>[],
    String locale = 'en',
  }) async {
    final dynamic data = await _client.post('/ai/ask', body: {
      'question': question,
      // The deployed backend AskDto rejects unknown fields (whitelist: true),
      // so we must NOT send `language` — it 400s every request ("property
      // language should not exist"). The backend auto-detects Arabic from the
      // question text. Re-add once AskDto accepts `language?` (docs §AI-1).
      if (conversationId != null) 'conversationId': conversationId,
      if (history.isNotEmpty) 'history': history,
    });
    return data as Map<String, dynamic>;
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
    return list.map((e) => e as Map<String, dynamic>).toList();
  }
}
