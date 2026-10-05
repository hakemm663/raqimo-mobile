import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/ai_ask_result.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/usecases/ask_ai.dart';
import '../../domain/usecases/confirm_proposal.dart';
import '../../domain/usecases/reject_proposal.dart';
import 'chat_state.dart';

/// Drives the AI Accountant chat. The AI only ever *proposes* write actions;
/// the backend stores them as `pending` and executes them only after the
/// user confirms via [confirmProposal] (POST /ai/confirm/:id). Nothing is
/// written to the business's data until then.
class ChatCubit extends Cubit<ChatState> {
  final AskAi _askAi;
  final ConfirmProposal _confirmProposal;
  final RejectProposal _rejectProposal;

  String? _conversationId;

  ChatCubit(this._askAi, this._confirmProposal, this._rejectProposal)
      : super(const ChatLoaded(<ChatMessage>[]));

  /// [locale] is the app's active BCP-47 language code ('en' or 'ar').
  /// It is forwarded to the backend so the AI replies in the app's language.
  Future<void> send(String text, {String locale = 'en'}) async {
    final ChatState current = state;
    final List<ChatMessage> existing =
        current is ChatLoaded ? current.messages : <ChatMessage>[];

    // Optimistic local echo — the user shouldn't wait for a round trip to
    // see their own message.
    final ChatMessage optimisticUserMessage = ChatMessage(
      id: 'pending-${DateTime.now().microsecondsSinceEpoch}',
      role: ChatRole.user,
      content: text,
      createdAt: DateTime.now(),
    );
    emit(ChatLoaded(<ChatMessage>[...existing, optimisticUserMessage], sending: true));

    final Either<Failure, AiAskResult> result = await _askAi(AskAiParams(
      question: text,
      conversationId: _conversationId,
      history: existing,
      locale: locale,
    ));

    result.fold(
      // Keep the user's own message even if the AI call failed.
      // fallback is English — §AI-ERR: inject locale for full localisation.
      (Failure f) => emit(ChatLoaded(
        <ChatMessage>[...existing, optimisticUserMessage],
        sending: false,
        sendError: mapFailureToMessage(f, fallback: 'Could not reach the AI Accountant.'),
      )),
      (AiAskResult res) {
        _conversationId = res.conversationId.isNotEmpty ? res.conversationId : _conversationId;
        emit(ChatLoaded(
          <ChatMessage>[...existing, optimisticUserMessage, res.message],
          sending: false,
        ));
      },
    );
  }

  Future<void> confirmProposal(String proposalId) async {
    final ChatState current = state;
    if (current is! ChatLoaded) return;
    emit(current.copyWith(sending: true));

    final Either<Failure, Unit> result = await _confirmProposal(proposalId);
    result.fold(
      (Failure f) => emit((state as ChatLoaded).copyWith(
        sending: false,
        sendError: mapFailureToMessage(f, fallback: 'Could not complete that action.'),
      )),
      (_) => emit(_removeProposal(proposalId).copyWith(
        sending: false,
        actionNotice: ChatActionNotice.done,
      )),
    );
  }

  Future<void> rejectProposal(String proposalId) async {
    final ChatState current = state;
    if (current is! ChatLoaded) return;
    emit(current.copyWith(sending: true));

    final Either<Failure, Unit> result = await _rejectProposal(proposalId);
    result.fold(
      (Failure f) => emit((state as ChatLoaded).copyWith(
        sending: false,
        sendError: mapFailureToMessage(f, fallback: 'Could not cancel that action.'),
      )),
      (_) => emit(_removeProposal(proposalId).copyWith(
        sending: false,
        actionNotice: ChatActionNotice.cancelled,
      )),
    );
  }

  /// Drops a proposal from whichever assistant message carries it, so a
  /// confirmed/rejected card can't be actioned twice.
  ChatLoaded _removeProposal(String proposalId) {
    final ChatLoaded current = state as ChatLoaded;
    final List<ChatMessage> updated = current.messages.map((ChatMessage m) {
      if (m.proposals.isEmpty) return m;
      final List<AiProposal> remaining =
          m.proposals.where((AiProposal p) => p.id != proposalId).toList();
      if (remaining.length == m.proposals.length) return m;
      return ChatMessage(
        id: m.id,
        role: m.role,
        content: m.content,
        createdAt: m.createdAt,
        proposals: remaining,
      );
    }).toList();
    return current.copyWith(messages: updated);
  }

  void dismissNotice() {
    final ChatState current = state;
    if (current is ChatLoaded) emit(current.copyWith(clearNotice: true));
  }
}
