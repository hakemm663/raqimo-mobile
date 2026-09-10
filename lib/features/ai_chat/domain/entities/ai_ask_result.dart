import 'chat_message.dart';

/// The result of one POST /ai/ask call: the assistant's reply (plain text
/// answer or a message carrying [ChatMessage.proposals]) plus the
/// conversation id to thread the next turn.
class AiAskResult {
  final ChatMessage message;
  final String conversationId;

  const AiAskResult({required this.message, required this.conversationId});
}
