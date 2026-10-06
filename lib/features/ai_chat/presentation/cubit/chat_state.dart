import '../../domain/entities/chat_message.dart';

/// Typed action-notice token — maps to a localized string in the view layer
/// so the Cubit stays locale-agnostic.
enum ChatActionNotice { done, cancelled }

sealed class ChatState {
  const ChatState();
}

class ChatLoading extends ChatState {
  const ChatLoading();
}

class ChatError extends ChatState {
  final String message;
  const ChatError(this.message);
}

class ChatLoaded extends ChatState {
  final List<ChatMessage> messages;
  final bool sending;

  /// Transient, one-shot UI notices — cleared via [dismissNotice], never
  /// persisted, never re-shown on the next build.
  final ChatActionNotice? actionNotice;
  final String? sendError;

  const ChatLoaded(
    this.messages, {
    this.sending = false,
    this.actionNotice,
    this.sendError,
  });

  ChatLoaded copyWith({
    List<ChatMessage>? messages,
    bool? sending,
    ChatActionNotice? actionNotice,
    String? sendError,
    bool clearNotice = false,
  }) {
    return ChatLoaded(
      messages ?? this.messages,
      sending: sending ?? this.sending,
      actionNotice: clearNotice ? null : (actionNotice ?? this.actionNotice),
      sendError: clearNotice ? null : (sendError ?? this.sendError),
    );
  }
}
