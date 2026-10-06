import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/ai_ask_result.dart';
import '../entities/chat_message.dart';
import '../repositories/ai_chat_repository.dart';

class AskAiParams {
  final String question;
  final String? conversationId;
  final List<ChatMessage> history;
  /// BCP-47 language code ('en' or 'ar'). Passed to the backend so the AI
  /// replies in the app's active locale even when the question text is in a
  /// different language.
  final String locale;
  const AskAiParams({
    required this.question,
    this.conversationId,
    this.history = const <ChatMessage>[],
    this.locale = 'en',
  });
}

class AskAi implements UseCase<AiAskResult, AskAiParams> {
  final AiChatRepository _repository;
  const AskAi(this._repository);

  @override
  Future<Either<Failure, AiAskResult>> call(AskAiParams params) =>
      _repository.ask(
        question: params.question,
        conversationId: params.conversationId,
        history: params.history,
        locale: params.locale,
      );
}
