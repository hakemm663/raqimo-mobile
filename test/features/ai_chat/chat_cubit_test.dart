import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_alert.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_ask_result.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_conversation.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_conversation_detail.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_stream_event.dart';
import 'package:raqimo/features/ai_chat/domain/entities/chat_message.dart';
import 'package:raqimo/features/ai_chat/domain/repositories/ai_chat_repository.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/ask_ai.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/ask_ai_stream.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/confirm_proposal.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/get_ai_alerts.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/reject_proposal.dart';
import 'package:raqimo/features/ai_chat/presentation/cubit/chat_cubit.dart';
import 'package:raqimo/features/ai_chat/presentation/cubit/chat_state.dart';

/// Hand-made fake (mocktail is not installed). Counts confirm calls and lets
/// the test control when the confirm future completes, so we can simulate a
/// double tap while the first call is still in flight.
class _FakeAiChatRepository implements AiChatRepository {
  int confirmCalls = 0;
  Completer<Either<Failure, Unit>>? gate;

  @override
  Future<Either<Failure, Unit>> confirm(String proposalId) {
    confirmCalls++;
    final Completer<Either<Failure, Unit>> c = gate ??= Completer<Either<Failure, Unit>>();
    return c.future;
  }

  @override
  Future<Either<Failure, Unit>> reject(String proposalId) async => right(unit);

  @override
  Future<Either<Failure, AiAskResult>> ask({
    required String question,
    String? conversationId,
    List<ChatMessage> history = const <ChatMessage>[],
    String locale = 'en',
  }) async =>
      right(AiAskResult(
        conversationId: 'c1',
        message: ChatMessage(
          id: 'a1',
          role: ChatRole.assistant,
          content: 'Review',
          createdAt: DateTime(2026),
          proposals: const <AiProposal>[AiProposal(id: 'p1', kind: ProposalKind.payment, summary: 'Payment of 500')],
        ),
      ));

  @override
  Stream<AiStreamEvent> askStream({
    required String question,
    String? conversationId,
    List<ChatMessage> history = const <ChatMessage>[],
    String locale = 'en',
  }) =>
      Stream<AiStreamEvent>.fromIterable(<AiStreamEvent>[
        AiStreamAnswerDeltaEvent('Review'),
        AiStreamProposalEvent(
            const AiProposal(id: 'p1', kind: ProposalKind.payment, summary: 'Payment of 500')),
        AiStreamDoneEvent(conversationId: 'c1'),
      ]);

  @override
  Future<Either<Failure, List<AiAlert>>> getAlerts() async => right(const <AiAlert>[]);

  @override
  Future<Either<Failure, List<AiConversation>>> getConversations() async =>
      right(const <AiConversation>[]);

  @override
  Future<Either<Failure, AiConversationDetail>> getConversation(String id) async =>
      left(const ServerFailure());

  @override
  Future<Either<Failure, Unit>> renameConversation(String id, String title) async => right(unit);

  @override
  Future<Either<Failure, Unit>> deleteConversation(String id) async => right(unit);
}

void main() {
  test('confirm is sent only once even when tapped twice in flight', () async {
    final _FakeAiChatRepository repo = _FakeAiChatRepository();
    final ChatCubit cubit = ChatCubit(
      AskAiStream(repo),
      AskAi(repo),
      ConfirmProposal(repo),
      RejectProposal(repo),
      GetAiAlerts(repo),
    );
    await cubit.send('record a payment of 500');
    // Let the stream events drain (fromIterable emits synchronously but
    // stream.listen callbacks are scheduled as microtasks).
    await Future<void>.delayed(Duration.zero);
    expect((cubit.state as ChatLoaded).messages.last.proposals.single.id, 'p1');

    // First tap starts the (gated) confirm; second tap must be ignored.
    final Future<void> first = cubit.confirmProposal('p1');
    final Future<void> second = cubit.confirmProposal('p1');
    repo.gate!.complete(right(unit));
    await Future.wait(<Future<void>>[first, second]);

    expect(repo.confirmCalls, 1);
    final ChatLoaded s = cubit.state as ChatLoaded;
    expect(s.sending, isFalse);
    expect(s.actionNotice, ChatActionNotice.done);
    // The confirmed card stays but outcome is confirmed — can't be actioned again.
    final AiProposal p = s.messages.expand((ChatMessage m) => m.proposals).single;
    expect(p.outcome, ProposalOutcome.confirmed);
    expect(p.canAct, isFalse);
    await cubit.close();
  });
}
