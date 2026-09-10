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
  const AskAiParams({
    required this.question,
    this.conversationId,
    this.history = const <ChatMessage>[],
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
      );
}
