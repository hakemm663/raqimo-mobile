import '../../domain/entities/chat_message.dart';

/// Typed action-notice token — maps to a localized string in the view layer.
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

/// Main loaded state. Covers idle, streaming, and completed turns.
///
/// [streaming] is true while the SSE stream is in progress.
/// [streamingTurnId] is the id of the assistant message being built.
/// [scrollToBottom] is set to true once per send to trigger an auto-scroll;
/// the view resets it to avoid spurious scrolls on rebuilds.
class ChatLoaded extends ChatState {
  final List<ChatMessage> messages;
  final bool sending;
  final bool streaming;

  /// Non-null while streaming; identifies which message to update.
  final String? streamingTurnId;

  /// Transient one-shot notices — cleared via [dismissNotice].
  final ChatActionNotice? actionNotice;
  final String? sendError;

  /// Flipped to true once per send so the view scrolls to the latest message.
  final bool scrollToBottom;

  const ChatLoaded(
    this.messages, {
    this.sending = false,
    this.streaming = false,
    this.streamingTurnId,
    this.actionNotice,
    this.sendError,
    this.scrollToBottom = false,
  });

  ChatLoaded copyWith({
    List<ChatMessage>? messages,
    bool? sending,
    bool? streaming,
    String? streamingTurnId,
    bool clearStreamingTurnId = false,
    ChatActionNotice? actionNotice,
    String? sendError,
    bool clearNotice = false,
    bool scrollToBottom = false,
  }) =>
      ChatLoaded(
        messages ?? this.messages,
        sending: sending ?? this.sending,
        streaming: streaming ?? this.streaming,
        streamingTurnId: clearStreamingTurnId ? null : (streamingTurnId ?? this.streamingTurnId),
        actionNotice: clearNotice ? null : (actionNotice ?? this.actionNotice),
        sendError: clearNotice ? null : (sendError ?? this.sendError),
        scrollToBottom: scrollToBottom,
      );

  /// Replace the message whose id matches [msg.id], or append it.
  ChatLoaded upsertMessage(ChatMessage msg) {
    final int idx = messages.indexWhere((ChatMessage m) => m.id == msg.id);
    final List<ChatMessage> next = List<ChatMessage>.of(messages);
    if (idx == -1) {
      next.add(msg);
    } else {
      next[idx] = msg;
    }
    return copyWith(messages: next);
  }
}
