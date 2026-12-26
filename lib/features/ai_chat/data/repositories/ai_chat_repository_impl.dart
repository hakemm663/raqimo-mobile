import 'package:fpdart/fpdart.dart';

import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/ai_alert.dart';
import '../../domain/entities/ai_ask_result.dart';
import '../../domain/entities/ai_conversation.dart';
import '../../domain/entities/ai_conversation_detail.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import '../datasources/ai_chat_remote_data_source.dart';
import '../models/ai_alert_model.dart';
import '../models/ai_conversation_model.dart';
import '../../domain/entities/ai_stream_event.dart';
import '../models/chat_message_model.dart';

class AiChatRepositoryImpl implements AiChatRepository {
  final AiChatRemoteDataSource _remote;
  const AiChatRepositoryImpl(this._remote);

  /// The server keeps a saved chat itself. Before that it takes the last 20
  /// turns, 2,000 letters each, and refuses the question when one is longer.
  static List<Map<String, String>> _turns(String? conversationId, List<ChatMessage> history) {
    if (conversationId != null) return const <Map<String, String>>[];
    final List<Map<String, String>> turns = <Map<String, String>>[
      for (final ChatMessage m in history)
        if (m.content.trim().isNotEmpty)
          <String, String>{
            'role': m.role == ChatRole.user ? 'user' : 'assistant',
            'content': m.content.length > 2000 ? m.content.substring(0, 2000) : m.content,
          },
    ];
    return turns.length > 20 ? turns.sublist(turns.length - 20) : turns;
  }

  @override
  Future<Either<Failure, AiAskResult>> ask({
    required String question,
    String? conversationId,
    List<ChatMessage> history = const <ChatMessage>[],
    String locale = 'en',
  }) async {
    try {
      final Map<String, dynamic> data = await _remote.ask(
        question: question,
        conversationId: conversationId,
        history: _turns(conversationId, history),
        locale: locale,
      );
      return right(AiAskResultModel.fromJson(data));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Stream<AiStreamEvent> askStream({
    required String question,
    String? conversationId,
    List<ChatMessage> history = const <ChatMessage>[],
    String locale = 'en',
  }) {
    return _remote.askStream(
      question: question,
      conversationId: conversationId,
      history: _turns(conversationId, history),
      locale: locale,
    );
  }

  @override
  Future<Either<Failure, Unit>> confirm(String proposalId) async {
    try {
      await _remote.confirm(proposalId);
      return right(unit);
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> reject(String proposalId) async {
    try {
      await _remote.reject(proposalId);
      return right(unit);
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<AiAlert>>> getAlerts() async {
    try {
      final List<Map<String, dynamic>> raw = await _remote.getAlerts();
      return right(raw.map(AiAlertModel.fromJson).toList(growable: false));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<AiConversation>>> getConversations() async {
    try {
      final List<dynamic> raw = await _remote.getConversations();
      return right(raw
          .whereType<Map<String, dynamic>>()
          .map(AiConversationModel.fromJson)
          .toList(growable: false));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> renameConversation(String id, String title) async {
    try {
      await _remote.renameConversation(id, title);
      return right(unit);
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, AiConversationDetail>> getConversation(String id) async {
    try {
      final Map<String, dynamic> raw = await _remote.getConversation(id);
      // One chat comes with `conversationId`; the list calls the same thing `id`.
      final AiConversation conv = AiConversationModel.fromJson(<String, dynamic>{...raw, 'id': id});
      final List<dynamic> msgs =
          (raw['messages'] as List<dynamic>?) ?? const <dynamic>[];
      final List<ChatMessage> messages = msgs
          .whereType<Map<String, dynamic>>()
          .map(_messageFromJson)
          .toList(growable: false);
      return right(AiConversationDetail(conversation: conv, messages: messages));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteConversation(String id) async {
    try {
      await _remote.deleteConversation(id);
      return right(unit);
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  static ChatMessage _messageFromJson(Map<String, dynamic> m) {
    final String role = (m['role'] as String?) ?? 'assistant';
    final String content = (m['content'] as String?) ?? '';
    final String id = (m['id'] as String?) ??
        '${role[0]}-${DateTime.now().microsecondsSinceEpoch}';
    return ChatMessage(
      id: id,
      role: role == 'user' ? ChatRole.user : ChatRole.assistant,
      content: content,
      createdAt: DateTime.tryParse((m['createdAt'] as String?) ?? '') ?? DateTime.now(),
      streamStatus: ChatStreamStatus.done,
    );
  }
}
