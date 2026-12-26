import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/ai_alert.dart';
import '../entities/ai_ask_result.dart';
import '../entities/ai_conversation.dart';
import '../entities/ai_conversation_detail.dart';
import '../entities/chat_message.dart';
import '../entities/ai_stream_event.dart';

abstract interface class AiChatRepository {
  /// Non-streaming ask (fallback when stream fails before first event).
  Future<Either<Failure, AiAskResult>> ask({
    required String question,
    String? conversationId,
    List<ChatMessage> history,
    String locale,
  });

  /// Streaming ask. Errors emitted on the stream are transport errors after
  /// the connection was established. Use [ask] as the fallback when the stream
  /// errors before yielding any event.
  Stream<AiStreamEvent> askStream({
    required String question,
    String? conversationId,
    List<ChatMessage> history,
    String locale,
  });

  Future<Either<Failure, Unit>> confirm(String proposalId);
  Future<Either<Failure, Unit>> reject(String proposalId);
  Future<Either<Failure, List<AiAlert>>> getAlerts();

  // ── Conversations ──────────────────────────────────────────────────────
  Future<Either<Failure, List<AiConversation>>> getConversations();

  /// Load a past conversation — returns its messages and metadata.
  Future<Either<Failure, AiConversationDetail>> getConversation(String id);

  Future<Either<Failure, Unit>> renameConversation(String id, String title);
  Future<Either<Failure, Unit>> deleteConversation(String id);
}
