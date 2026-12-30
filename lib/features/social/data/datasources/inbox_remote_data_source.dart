import 'package:http/http.dart' as http;

import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/inbox.dart';
import '../models/inbox_models.dart';

class InboxRemoteDataSource {
  const InboxRemoteDataSource(this._client);
  final BackendApiClient _client;

  static String _chat(String id) => '/social/conversations/$id';

  Future<InboxSetup> getSetup() async {
    final Map<String, dynamic> j = unwrapObject(await _client.get('/social/status'));
    final List<Map<String, dynamic>> channels =
        (j['channels'] as List<dynamic>? ?? const <dynamic>[]).cast<Map<String, dynamic>>();
    return (
      connected: channels.any((Map<String, dynamic> c) => c['status'] != 'disconnected'),
      aiReady: j['aiAgent'] == true,
      broken: <String>[
        for (final Map<String, dynamic> c in channels)
          if (c['status'] == 'error') c['name'] as String? ?? ChatPlatform.of(c['platform'] as String?).label,
      ],
    );
  }

  Future<List<Chat>> getChats(ChatFilter filter, {ChatPlatform? platform, String? search, required int max}) async =>
      (await _client.getAll('/social/conversations', query: chatQuery(filter, platform, search), max: max))
          .cast<Map<String, dynamic>>()
          .map(chatFromJson)
          .toList();

  Future<Map<String, String>> getPhotos(List<String> ids) async {
    final Map<String, dynamic> j =
        unwrapObject(await _client.post('/social/conversations/avatars', body: <String, dynamic>{'ids': ids}));
    return <String, String>{
      for (final MapEntry<String, dynamic> e in j.entries)
        if (e.value case final String url when url.isNotEmpty) e.key: url,
    };
  }

  /// The newest 200 messages, or the 200 before [before].
  Future<ChatThread> getThread(String id, {DateTime? before}) async => threadFromJson(unwrapObject(await _client
      .get(_chat(id), query: <String, String?>{if (before != null) 'before': before.toUtc().toIso8601String()})));

  Future<void> markRead(String id) => _client.post('${_chat(id)}/read');
  Future<void> sendText(String id, String text, {required String key}) async =>
      _mustBeSent(await _client.post('${_chat(id)}/messages', body: <String, dynamic>{'text': text, 'clientKey': key}));

  /// A key the server has seen brings back its message, also one that failed.
  static void _mustBeSent(dynamic answer) {
    final Map<String, dynamic> m = unwrapObject(answer);
    if (m['status'] == 'failed') {
      throw BackendApiException(400, m['error'] as String? ?? 'The message was not sent.', code: 'send_failed');
    }
  }

  /// Straight to storage with a signed link, then the server sends it on.
  Future<void> sendPhoto(String id, ChatPhoto photo, {String? caption, required String key}) async {
    final Map<String, dynamic> slot = unwrapObject(await _client
        .post('${_chat(id)}/attachments/upload-url', body: <String, dynamic>{'contentType': photo.contentType}));
    try {
      final http.Response r = await http
          .put(Uri.parse(slot['signedUrl'] as String),
              headers: <String, String>{'Content-Type': photo.contentType}, body: photo.bytes)
          .timeout(const Duration(seconds: 60));
      if (r.statusCode >= 400) throw BackendApiException(r.statusCode, 'upload_failed');
    } on BackendApiException {
      rethrow;
    } catch (_) {
      throw const BackendApiException(0, 'upload_failed', isNetwork: true);
    }
    _mustBeSent(await _client.post('${_chat(id)}/attachments', body: <String, dynamic>{
      'clientKey': key,
      'storagePath': slot['storagePath'],
      if (caption != null) 'caption': caption,
      'fileName': photo.fileName.length > 120 ? photo.fileName.substring(0, 120) : photo.fileName,
    }));
  }

  Future<void> sendTemplate(String id, ChatTemplate t, List<String> values) => _client
      .post('${_chat(id)}/template', body: <String, dynamic>{'name': t.name, 'language': t.language, 'params': values});

  Future<void> sendProducts(String id, List<String> productIds, {String? text, required String key}) async =>
      _mustBeSent(await _client.post('${_chat(id)}/products',
          body: <String, dynamic>{'productIds': productIds, if (text != null) 'text': text, 'clientKey': key}));

  Future<List<ChatOrder>> getOrders(String id) async =>
      unwrapList(await _client.get('${_chat(id)}/orders')).cast<Map<String, dynamic>>().map(chatOrderFromJson).toList();

  Future<void> sendOrder(String id, String orderId, {required String key}) async => _mustBeSent(
      await _client.post('${_chat(id)}/order', body: <String, dynamic>{'orderId': orderId, 'clientKey': key}));

  Future<bool> suggest(String id) async => unwrapObject(await _client.post('${_chat(id)}/ai-draft'))['handoff'] == true;

  Future<void> sendSuggestion(String messageId, {String? text}) =>
      _client.post('/social/messages/$messageId/approve', body: <String, dynamic>{if (text != null) 'text': text});
  Future<void> dropSuggestion(String messageId) => _client.post('/social/messages/$messageId/discard');
  Future<void> react(String messageId, String? emoji) =>
      _client.post('/social/messages/$messageId/react', body: <String, dynamic>{'emoji': emoji});
  Future<void> hideMessage(String messageId) => _client.delete('/social/messages/$messageId');
  Future<void> update(String id, Map<String, dynamic> patch) => _client.patch(_chat(id), body: patch);

  Future<List<SavedReply>> getSavedReplies() async => <SavedReply>[
        for (final Map<String, dynamic> r
            in unwrapList(await _client.get('/social/quick-replies')).cast<Map<String, dynamic>>())
          (id: r['id'] as String, shortcut: r['shortcut'] as String? ?? '', text: r['body'] as String? ?? ''),
      ];

  Future<List<ChatTemplate>> getTemplates(String id) async => <ChatTemplate>[
        for (final Map<String, dynamic> t
            in unwrapList(await _client.get('${_chat(id)}/templates')).cast<Map<String, dynamic>>())
          ChatTemplate(
            name: t['name'] as String,
            language: t['language'] as String,
            body: t['body'] as String? ?? '',
            blanks: (t['params'] as num?)?.toInt() ?? 0,
          ),
      ];
}
