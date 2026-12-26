import '../../data/models/ai_stream_event.dart';
import '../entities/chat_message.dart';
import '../repositories/ai_chat_repository.dart';

class AskAiStreamParams {
  final String question;
  final String? conversationId;
  final List<ChatMessage> history;
  final String locale;

  const AskAiStreamParams({
    required this.question,
    this.conversationId,
    this.history = const <ChatMessage>[],
    this.locale = 'en',
  });
}

class AskAiStream {
  final AiChatRepository _repository;
  const AskAiStream(this._repository);

  Stream<AiStreamEvent> call(AskAiStreamParams params) => _repository.askStream(
        question: params.question,
        conversationId: params.conversationId,
        history: params.history,
        locale: params.locale,
      );
}
