import 'ai_conversation.dart';
import 'chat_message.dart';

/// A past conversation with its full message list.
class AiConversationDetail {
  final AiConversation conversation;
  final List<ChatMessage> messages;
  const AiConversationDetail({required this.conversation, required this.messages});
}
