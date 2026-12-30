import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'package:raqimo/features/ai_chat/domain/entities/ai_stream_event.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_ask_result.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_alert.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_conversation.dart';
import 'package:raqimo/features/ai_chat/domain/entities/chat_message.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_conversation_detail.dart';
import 'package:raqimo/features/ai_chat/domain/repositories/ai_chat_repository.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/ask_ai.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/ask_ai_stream.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/confirm_proposal.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/get_ai_alerts.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/reject_proposal.dart';
import 'package:raqimo/features/ai_chat/presentation/cubit/chat_cubit.dart';
import 'package:raqimo/features/ai_chat/presentation/cubit/chat_state.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/error/failures.dart';

// ── Fakes ──────────────────────────────────────────────────────────────────

typedef StreamFactory = Stream<AiStreamEvent> Function(AskAiStreamParams);
typedef AskFactory = Future<Either<Failure, AiAskResult>> Function(AskAiParams);
typedef ConfirmFactory = Future<Either<Failure, Unit>> Function(String);

class FakeRepo implements AiChatRepository {
  @override
  Stream<AiStreamEvent> askStream(
      {required String question,
      String? conversationId,
      List<ChatMessage> history = const [],
      String locale = 'en'}) async* {}
  @override
  Future<Either<Failure, AiAskResult>> ask(
          {required String question,
          String? conversationId,
          List<ChatMessage> history = const [],
          String locale = 'en'}) async =>
      right(AiAskResult(
          conversationId: '',
          message: ChatMessage(id: 'x', role: ChatRole.assistant, content: '', createdAt: DateTime.now())));
  @override
  Future<Either<Failure, Unit>> confirm(String id) async => right(unit);
  @override
  Future<Either<Failure, Unit>> reject(String id) async => right(unit);
  @override
  Future<Either<Failure, List<AiAlert>>> getAlerts() async => right(const <AiAlert>[]);
  @override
  Future<Either<Failure, List<AiConversation>>> getConversations() async => right(const <AiConversation>[]);
  @override
  Future<Either<Failure, AiConversationDetail>> getConversation(String id) async => right(AiConversationDetail(
        conversation: AiConversation(id: id, title: 'Chat', createdAt: DateTime.now(), updatedAt: DateTime.now()),
        messages: const <ChatMessage>[],
      ));
  @override
  Future<Either<Failure, Unit>> renameConversation(String id, String title) async => right(unit);
  @override
  Future<Either<Failure, Unit>> deleteConversation(String id) async => right(unit);
}

class _FakeStream extends AskAiStream {
  _FakeStream(StreamFactory f)
      : _factory = f,
        super(_FakeRepo2());
  final StreamFactory _factory;
  @override
  Stream<AiStreamEvent> call(AskAiStreamParams p) => _factory(p);
}

class _FakeAsk extends AskAi {
  _FakeAsk(AskFactory f)
      : _factory = f,
        super(_FakeRepo2());
  final AskFactory _factory;
  @override
  Future<Either<Failure, AiAskResult>> call(AskAiParams p) => _factory(p);
}

class _FakeConfirm extends ConfirmProposal {
  _FakeConfirm(ConfirmFactory f)
      : _factory = f,
        super(_FakeRepo2());
  final ConfirmFactory _factory;
  int callCount = 0;
  @override
  Future<Either<Failure, Unit>> call(String id) {
    callCount++;
    return _factory(id);
  }
}

class _FakeRepo2 extends FakeRepo {}

ChatCubit _makeCubit({
  StreamFactory? streamFn,
  AskFactory? askFn,
  ConfirmFactory? confirmFn,
}) {
  final repo = _FakeRepo2();
  return ChatCubit(
    _FakeStream(streamFn ??
        ((_) async* {
          yield AiStreamDoneEvent();
        })),
    _FakeAsk(askFn ??
        ((_) async => right(AiAskResult(
            conversationId: '',
            message: ChatMessage(id: 'fb', role: ChatRole.assistant, content: 'ok', createdAt: DateTime.now()))))),
    _FakeConfirm(confirmFn ?? ((_) async => right(unit))),
    RejectProposal(repo),
    GetAiAlerts(repo),
  );
}

void main() {
  group('ChatCubit — streaming', () {
    test('initial state is empty ChatLoaded', () {
      final c = _makeCubit();
      expect(c.state, isA<ChatLoaded>());
      expect((c.state as ChatLoaded).messages, isEmpty);
      c.close();
    });

    test('send adds user msg and pending assistant immediately', () async {
      final ctrl = StreamController<AiStreamEvent>();
      final c = _makeCubit(streamFn: (_) => ctrl.stream);
      final states = <ChatState>[];
      c.stream.listen(states.add);

      unawaited(c.send('What is my balance?'));
      await Future<void>.delayed(Duration.zero);

      expect(states, isNotEmpty);
      final first = states.first as ChatLoaded;
      expect(first.messages.length, 2);
      expect(first.messages[0].role, ChatRole.user);
      expect(first.messages[1].streamStatus, ChatStreamStatus.pending);
      expect(first.sending, isTrue);

      unawaited(ctrl.close());
      await c.close();
    });

    test('answer delta accumulates in content', () async {
      final c = _makeCubit(streamFn: (_) async* {
        yield AiStreamRunEvent('r1');
        yield AiStreamAnswerDeltaEvent('Hello ');
        yield AiStreamAnswerDeltaEvent('world');
        yield AiStreamDoneEvent();
      });

      await c.send('hi');
      await Future<void>.delayed(const Duration(milliseconds: 30));

      final s = c.state as ChatLoaded;
      expect(s.messages.last.content, 'Hello world');
      expect(s.messages.last.streamStatus, ChatStreamStatus.done);
      await c.close();
    });

    test('stream error before first event falls back to ask()', () async {
      bool askCalled = false;
      final c = _makeCubit(
        streamFn: (_) async* {
          throw Exception('network');
        },
        askFn: (p) async {
          askCalled = true;
          return right(AiAskResult(
            conversationId: 'cid',
            message: ChatMessage(
              id: 'fb',
              role: ChatRole.assistant,
              content: 'Fallback',
              createdAt: DateTime.now(),
              charts: const <AnswerChart>[
                AnswerChart(id: 'c', title: 'T', isMoney: true, points: <({String label, double value})>[]),
              ],
            ),
          ));
        },
      );

      await c.send('question');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(askCalled, isTrue);
      final s = c.state as ChatLoaded;
      expect(s.messages.last.content, 'Fallback');
      expect(s.messages.last.charts, hasLength(1));
      expect(s.messages.last.streamStatus, ChatStreamStatus.done);
      await c.close();
    });

    test('an answer that arrives after New chat is dropped, with its conversation', () async {
      final Completer<Either<Failure, AiAskResult>> late = Completer<Either<Failure, AiAskResult>>();
      final List<String?> conversations = <String?>[];
      final c = _makeCubit(
        streamFn: (_) async* {
          throw Exception('network');
        },
        askFn: (p) {
          conversations.add(p.conversationId);
          return late.future;
        },
      );
      await c.send('old');
      await pumpEventQueue();
      c.startNewChat();
      late.complete(right(AiAskResult(
        conversationId: 'old-id',
        message: ChatMessage(id: 'fb', role: ChatRole.assistant, content: 'Late', createdAt: DateTime(2027)),
      )));
      await pumpEventQueue();
      expect((c.state as ChatLoaded).messages, isEmpty);
      await c.send('new');
      await pumpEventQueue();
      expect(conversations, <String?>[null, null]);
      await c.close();
    });

    test('stop marks turn as aborted', () async {
      final ctrl = StreamController<AiStreamEvent>();
      final c = _makeCubit(streamFn: (_) => ctrl.stream);

      unawaited(c.send('question'));
      await Future<void>.delayed(Duration.zero);
      ctrl.add(AiStreamRunEvent('r1'));
      ctrl.add(AiStreamAnswerDeltaEvent('partial'));
      await Future<void>.delayed(Duration.zero);

      await c.stop();

      final s = c.state as ChatLoaded;
      expect(s.streaming, isFalse);
      expect(s.messages.last.streamStatus, ChatStreamStatus.aborted);

      unawaited(ctrl.close());
      await c.close();
    });

    test('plan event sets plan on message', () async {
      final c = _makeCubit(streamFn: (_) async* {
        yield AiStreamPlanEvent(const AgentPlan(
          id: 'pl1',
          intent: 'close deal',
          steps: [AgentPlanStep(n: 1, text: 'Read contacts')],
        ));
        yield AiStreamDoneEvent();
      });
      await c.send('close deal');
      await Future<void>.delayed(const Duration(milliseconds: 30));

      final s = c.state as ChatLoaded;
      expect(s.messages.last.plan, isNotNull);
      expect(s.messages.last.plan!.intent, 'close deal');
      await c.close();
    });

    test('step events accumulate on message', () async {
      final c = _makeCubit(streamFn: (_) async* {
        yield AiStreamStepEvent(
            const AgentStep(id: 's1', kind: AgentStepKind.read, label: 'Reading', status: AgentStepStatus.running));
        yield AiStreamStepEvent(const AgentStep(
            id: 's1',
            kind: AgentStepKind.read,
            label: 'Reading',
            status: AgentStepStatus.done,
            durationMs: 300,
            summary: '5 found'));
        yield AiStreamDoneEvent();
      });
      await c.send('question');
      await Future<void>.delayed(const Duration(milliseconds: 30));

      final s = c.state as ChatLoaded;
      expect(s.messages.last.steps.length, 1);
      expect(s.messages.last.steps[0].status, AgentStepStatus.done);
      expect(s.messages.last.steps[0].summary, '5 found');
      await c.close();
    });
  });

  group('confirm in-flight guard', () {
    test('confirm not called twice for same id', () async {
      final _FakeConfirm fakeConfirm = _FakeConfirm((_) async => right(unit));
      final repo = _FakeRepo2();
      final c = ChatCubit(
        _FakeStream((_) async* {
          yield AiStreamProposalEvent(const AiProposal(id: 'p1', kind: ProposalKind.invoice));
          yield AiStreamDoneEvent();
        }),
        _FakeAsk((_) async => right(AiAskResult(
            conversationId: '',
            message: ChatMessage(id: 'x', role: ChatRole.assistant, content: '', createdAt: DateTime.now())))),
        fakeConfirm,
        RejectProposal(repo),
        GetAiAlerts(repo),
      );

      await c.send('invoice');
      await Future<void>.delayed(const Duration(milliseconds: 30));

      // Fire twice rapidly
      unawaited(c.confirmProposal('p1'));
      unawaited(c.confirmProposal('p1'));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(fakeConfirm.callCount, 1);
      await c.close();
    });
  });

  group('startNewChat', () {
    test('resets messages', () async {
      final c = _makeCubit(streamFn: (_) async* {
        yield AiStreamAnswerDeltaEvent('hi');
        yield AiStreamDoneEvent();
      });
      await c.send('hi');
      await Future<void>.delayed(const Duration(milliseconds: 30));

      c.startNewChat();
      expect((c.state as ChatLoaded).messages, isEmpty);
      await c.close();
    });
  });

  group('stream hang (issue 2)', () {
    test('onDone without done event marks turn interrupted', () async {
      final ctrl = StreamController<AiStreamEvent>();
      final c = _makeCubit(streamFn: (_) => ctrl.stream);

      unawaited(c.send('question'));
      await Future<void>.delayed(Duration.zero);
      ctrl.add(AiStreamRunEvent('r1'));
      ctrl.add(AiStreamAnswerDeltaEvent('partial answer'));
      await Future<void>.delayed(Duration.zero);
      // Close stream WITHOUT sending done event.
      await ctrl.close();
      await Future<void>.delayed(const Duration(milliseconds: 30));

      final s = c.state as ChatLoaded;
      expect(s.messages.last.streamStatus, ChatStreamStatus.error);
      expect(s.streaming, isFalse);
      expect(s.messages.last.content, 'partial answer'); // content kept
      await c.close();
    });
  });

  group('fallback guard (issue 3)', () {
    test('401 error is NOT fallen back — shows auth message directly', () async {
      bool askCalled = false;
      final ctrl = StreamController<AiStreamEvent>();
      final c = _makeCubit(
        streamFn: (_) => ctrl.stream,
        askFn: (p) async {
          askCalled = true;
          return right(AiAskResult(
            conversationId: '',
            message: ChatMessage(id: 'fb', role: ChatRole.assistant, content: 'Fallback', createdAt: DateTime.now()),
          ));
        },
      );

      unawaited(c.send('question'));
      await Future<void>.delayed(Duration.zero);
      ctrl.addError(const BackendApiException(401, 'Unauthorized'));
      await ctrl.close();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(askCalled, isFalse, reason: '401 must not trigger fallback');
      final s = c.state as ChatLoaded;
      expect(s.messages.last.streamStatus, ChatStreamStatus.error);
      expect(s.sendError, ChatErrorReason.streamErrorAuth);
      await c.close();
    });

    test('429 error shows rate limit message, no fallback', () async {
      bool askCalled = false;
      final ctrl = StreamController<AiStreamEvent>();
      final c = _makeCubit(
        streamFn: (_) => ctrl.stream,
        askFn: (p) async {
          askCalled = true;
          return right(AiAskResult(
            conversationId: '',
            message: ChatMessage(id: 'fb', role: ChatRole.assistant, content: 'Fallback', createdAt: DateTime.now()),
          ));
        },
      );

      unawaited(c.send('hi'));
      await Future<void>.delayed(Duration.zero);
      ctrl.addError(const BackendApiException(429, 'Rate limited'));
      await ctrl.close();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(askCalled, isFalse, reason: '429 must not trigger fallback');
      final s = c.state as ChatLoaded;
      expect(s.sendError, ChatErrorReason.streamErrorRate);
      await c.close();
    });
  });

  group('proposal saving state (issue 1)', () {
    test('confirmProposal shows saving then confirmed on success', () async {
      final c = _makeCubit(streamFn: (_) async* {
        yield AiStreamProposalEvent(const AiProposal(id: 'p1', kind: ProposalKind.invoice));
        yield AiStreamDoneEvent();
      });
      await c.send('invoice');
      await Future<void>.delayed(const Duration(milliseconds: 30));

      // Before calling confirm, proposal should be pending.
      final before = (c.state as ChatLoaded).messages.last;
      final proposal = before.proposals.first;
      expect(proposal.outcome, ProposalOutcome.pending);

      // After confirm, should be confirmed.
      await c.confirmProposal('p1');
      final after = (c.state as ChatLoaded).messages.last;
      expect(after.proposals.first.outcome, ProposalOutcome.confirmed);
      await c.close();
    });

    test('confirmProposal reverts to pending with failure reason on error', () async {
      final repo = _FakeRepo2();
      final c = ChatCubit(
        _FakeStream((_) async* {
          yield AiStreamProposalEvent(const AiProposal(id: 'p2', kind: ProposalKind.expense));
          yield AiStreamDoneEvent();
        }),
        _FakeAsk((_) async => right(AiAskResult(
            conversationId: '',
            message: ChatMessage(id: 'x', role: ChatRole.assistant, content: '', createdAt: DateTime.now())))),
        _FakeConfirm((_) async => left(const NetworkFailure())),
        RejectProposal(repo),
        GetAiAlerts(repo),
      );
      await c.send('expense');
      await Future<void>.delayed(const Duration(milliseconds: 30));

      await c.confirmProposal('p2');
      final proposal = (c.state as ChatLoaded).messages.last.proposals.first;
      expect(proposal.outcome, ProposalOutcome.pending);
      expect(proposal.failureReason, ChatErrorReason.proposalMaybeSaved);
      await c.close();
    });
  });
}
