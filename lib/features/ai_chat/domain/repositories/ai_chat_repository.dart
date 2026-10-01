import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/ai_alert.dart';
import '../entities/ai_ask_result.dart';
import '../entities/chat_message.dart';

abstract interface class AiChatRepository {
  /// Ask the AI Accountant. Returns a plain text answer, or a message
  /// carrying pending [AiProposal]s the user must confirm before anything
  /// is saved. [history] threads recent turns when there's no server-side
  /// conversation yet.
  Future<Either<Failure, AiAskResult>> ask({
    required String question,
    String? conversationId,
    List<ChatMessage> history,
  });

  /// Execute a pending proposal for real (POST /ai/confirm/:id).
  Future<Either<Failure, Unit>> confirm(String proposalId);

  /// Cancel a pending proposal without executing it (POST /ai/reject/:id).
  Future<Either<Failure, Unit>> reject(String proposalId);

  /// Proactive CFO alerts (GET /ai/alerts) — pure Postgres, no model call.
  Future<Either<Failure, List<AiAlert>>> getAlerts();
}
