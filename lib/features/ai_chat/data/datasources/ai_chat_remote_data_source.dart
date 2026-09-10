import '../../../../core/api/backend_api_client.dart';

abstract interface class AiChatRemoteDataSource {
  Future<Map<String, dynamic>> ask({
    required String question,
    String? conversationId,
    List<Map<String, String>> history,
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
  }) async {
    final dynamic data = await _client.post('/ai/ask', body: {
      'question': question,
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
