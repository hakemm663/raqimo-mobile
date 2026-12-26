import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/features/ai_chat/data/datasources/ai_chat_remote_data_source.dart';
import 'package:raqimo/features/ai_chat/data/repositories/ai_chat_repository_impl.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_conversation_detail.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_prefs.dart';
import 'package:raqimo/features/ai_chat/domain/entities/chat_message.dart';
import 'package:raqimo/features/ai_chat/domain/repositories/ai_prefs_repository.dart';
import 'package:raqimo/features/ai_chat/presentation/services/ai_tts_service.dart';

class _Client extends BackendApiClient {
  _Client() : super(businessIdProvider: () => 'b');
  Object? body;

  /// Exactly what the server sends for one chat: there is no `id`.
  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async => <String, dynamic>{
        'conversationId': 'c1',
        'title': 'Late invoices',
        'messages': <dynamic>[
          <String, dynamic>{'id': 'm1', 'role': 'user', 'content': 'Who is late?', 'createdAt': '2026-12-20T10:00:00Z'},
        ],
      };
  @override
  Stream<String> postStream(String path, {Object? body}) {
    this.body = body;
    return const Stream<String>.empty();
  }
}

class _Prefs implements AiPrefsRepository {
  @override
  AiPrefs read() => const AiPrefs(model: AiModel.fast, effort: AiEffort.low, mode: AiMode.ask);
  @override
  Future<void> save(AiPrefs prefs) async {}
}

void main() {
  final List<ChatMessage> history = <ChatMessage>[
    for (int i = 0; i < 25; i++)
      ChatMessage(
          id: '$i',
          role: i.isEven ? ChatRole.user : ChatRole.assistant,
          content: 'x' * 3000,
          createdAt: DateTime(2026)),
  ];

  Future<Map<String, dynamic>> sent({String? conversationId}) async {
    final _Client client = _Client();
    await AiChatRepositoryImpl(AiChatRemoteDataSourceImpl(client, _Prefs()))
        .askStream(question: 'Hi there', conversationId: conversationId, history: history, locale: 'ar')
        .drain<void>();
    return client.body! as Map<String, dynamic>;
  }

  test('sends the choices, and no more history than the server takes', () async {
    final Map<String, dynamic> body = await sent();
    expect(
        <Object?>[body['model'], body['effort'], body['mode'], body['locale']], <String>['fast', 'low', 'ask', 'ar']);
    final List<Map<String, String>> turns = body['history'] as List<Map<String, String>>;
    expect(turns, hasLength(20));
    expect(turns.first['content'], hasLength(2000));
  });

  test('a saved chat sends its id only', () async {
    final Map<String, dynamic> body = await sent(conversationId: 'c1');
    expect(body['conversationId'], 'c1');
    expect(body.containsKey('history'), isFalse);
  });

  test('a saved chat opens from the server answer', () async {
    final AiConversationDetail chat =
        (await AiChatRepositoryImpl(AiChatRemoteDataSourceImpl(_Client(), _Prefs())).getConversation('c1'))
            .getOrElse((_) => throw StateError('did not open'));
    expect(chat.conversation.id, 'c1');
    expect(chat.messages.single.content, 'Who is late?');
  });

  test('the voice reads words, not markdown', () {
    expect(AiTtsService.spoken('## Late\n- **Two** invoices, see [here](https://x.y)\n\n|---|---|'),
        'Late\nTwo invoices, see here');
  });
}
