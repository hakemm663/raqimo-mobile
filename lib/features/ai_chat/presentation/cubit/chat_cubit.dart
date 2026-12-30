import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/ai_stream_event.dart';
import '../../domain/entities/ai_ask_result.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/ai_alert.dart';
import '../../domain/usecases/ask_ai.dart';
import '../../domain/usecases/ask_ai_stream.dart';
import '../../domain/usecases/confirm_proposal.dart';
import '../../domain/usecases/get_ai_alerts.dart';
import '../../domain/usecases/reject_proposal.dart';
import '../../../../core/usecases/usecase.dart';
import 'chat_state.dart';

/// Maximum silence between SSE events before we interrupt the turn.
const Duration _kIdleTimeout = Duration(seconds: 60);

/// Drives the AI chat screen.
///
/// Streaming lifecycle per send:
///  1. Emit user message optimistically; set sending=true.
///  2. Subscribe to `askStream`. First event → set streaming=true.
///  3. For each event update the in-progress assistant turn.
///  4. `done` event or stream close after first event → set streaming=false.
///  5. If the stream errors before the first event:
///     - Transport failure or 404 → fallback to `ask`.
///     - 401 / 402 / 403 / 429 / validation → show real message, no fallback.
///  6. Idle timeout: if no event for [_kIdleTimeout], interrupt the turn.
///
/// Confirm/Reject: show "Saving" state; commit only after the server confirms.
class ChatCubit extends Cubit<ChatState> {
  final AskAiStream _askAiStream;
  final AskAi _askAi;
  final ConfirmProposal _confirmProposal;
  final RejectProposal _rejectProposal;
  final GetAiAlerts _getAlerts;

  String? _conversationId;

  /// Null until the first answer of a new chat arrives.
  String? get conversationId => _conversationId;
  StreamSubscription<AiStreamEvent>? _streamSub;
  Timer? _idleTimer;

  /// Changes when the turn on screen ends or is replaced; a late answer is then dropped.
  int _turn = 0;

  /// Proposal ids with a confirm/reject already in flight.
  final Set<String> _inFlight = <String>{};

  ChatCubit(
    this._askAiStream,
    this._askAi,
    this._confirmProposal,
    this._rejectProposal,
    this._getAlerts,
  ) : super(const ChatLoaded(<ChatMessage>[]));

  /// Current alerts for empty-chat greeting chips (populated lazily).
  List<AiAlert> alerts = const <AiAlert>[];

  /// Loads alerts once to populate the empty-chat greeting chips.
  Future<void> loadAlerts() async {
    final result = await _getAlerts(const NoParams());
    result.fold((_) {}, (list) {
      alerts = list;
      if (state is ChatLoaded && (state as ChatLoaded).messages.isEmpty) {
        emit(const ChatLoaded(<ChatMessage>[]));
      }
    });
  }

  Future<void> send(String text, {String locale = 'en'}) async {
    if (text.trim().isEmpty) return;
    final ChatState current = state;
    final List<ChatMessage> existing = current is ChatLoaded ? current.messages : <ChatMessage>[];

    await _cancelStream();

    final String userId = 'u-${DateTime.now().microsecondsSinceEpoch}';
    final String assistantId = 'a-${DateTime.now().microsecondsSinceEpoch + 1}';

    final ChatMessage userMsg = ChatMessage(
      id: userId,
      role: ChatRole.user,
      content: text,
      createdAt: DateTime.now(),
    );
    final ChatMessage pendingAssistant = ChatMessage(
      id: assistantId,
      role: ChatRole.assistant,
      content: '',
      createdAt: DateTime.now(),
      streamStatus: ChatStreamStatus.pending,
    );

    emit(ChatLoaded(
      <ChatMessage>[...existing, userMsg, pendingAssistant],
      sending: true,
      streaming: false,
      streamingTurnId: assistantId,
      scrollToBottom: true,
    ));

    bool receivedFirstEvent = false;
    bool handled = false; // set to true once onError/onDone has committed a result

    void resetIdleTimer() {
      _idleTimer?.cancel();
      _idleTimer = Timer(_kIdleTimeout, () {
        if (isClosed) return;
        _cancelStream();
        _markInterrupted(assistantId, ChatErrorReason.streamTimedOut);
      });
    }

    _streamSub = _askAiStream(AskAiStreamParams(
      question: text,
      conversationId: _conversationId,
      history: existing,
      locale: locale,
    )).listen(
      (AiStreamEvent event) {
        if (event is AiStreamAliveEvent) {
          resetIdleTimer();
          return;
        }
        if (!receivedFirstEvent) {
          receivedFirstEvent = true;
          _setStreaming(assistantId);
        }
        resetIdleTimer();
        _applyEvent(assistantId, event);
        // The answer is complete: silence after it is not a failure.
        if (event is AiStreamDoneEvent || event is AiStreamErrorEvent) _idleTimer?.cancel();
      },
      onError: (Object err, StackTrace st) async {
        _idleTimer?.cancel();
        if (handled) return;
        if (!receivedFirstEvent) {
          // Decide whether to fall back or show the real error.
          final _StreamErrorDecision decision = _decideOnError(err);
          if (decision is _SedFallback) {
            handled = true;
            await _fallbackAsk(
              text: text,
              locale: locale,
              history: existing,
              userMsg: userMsg,
              assistantId: assistantId,
            );
          } else if (decision is _SedError) {
            handled = true;
            _setErrorReason(assistantId, decision.reason);
          }
        } else {
          // Error mid-stream: mark as interrupted.
          handled = true;
          _markInterrupted(assistantId, ChatErrorReason.streamServerError);
        }
      },
      onDone: () {
        _idleTimer?.cancel();
        if (handled) return; // onError already committed a result
        if (!receivedFirstEvent) {
          // Empty stream with no events: fall back.
          handled = true;
          _fallbackAsk(
            text: text,
            locale: locale,
            history: existing,
            userMsg: userMsg,
            assistantId: assistantId,
          );
          return;
        }
        // If still streaming (no `done` event arrived), mark as interrupted.
        final ChatState cur = state;
        if (cur is ChatLoaded && cur.streaming) {
          _markInterrupted(assistantId, ChatErrorReason.streamInterrupted);
        }
        // Else: `done` event already ended the turn — nothing to do.
      },
    );

    resetIdleTimer();
  }

  /// Cancel the in-progress stream and mark the turn as aborted.
  Future<void> stop() async {
    _idleTimer?.cancel();
    await _cancelStream();

    final ChatState current = state;
    if (current is ChatLoaded && current.streamingTurnId != null) {
      final String id = current.streamingTurnId!;
      final int idx = current.messages.indexWhere((ChatMessage m) => m.id == id);
      if (idx != -1) {
        final ChatMessage aborted = current.messages[idx].copyWith(streamStatus: ChatStreamStatus.aborted);
        emit(current.upsertMessage(aborted).copyWith(
              sending: false,
              streaming: false,
              clearStreamingTurnId: true,
            ));
        return;
      }
    }
    if (current is ChatLoaded) {
      emit(current.copyWith(
        sending: false,
        streaming: false,
        clearStreamingTurnId: true,
      ));
    }
  }

  /// Mark a proposal as [saving], call confirm, then commit or revert.
  Future<void> confirmProposal(String proposalId) async {
    final ChatState current = state;
    if (current is! ChatLoaded) return;
    if (!_inFlight.add(proposalId)) return;

    // Show "Saving…" with both buttons disabled.
    emit(_setProposal(
        current, proposalId, (AiProposal p) => p.copyWith(outcome: ProposalOutcome.saving, clearFailure: true)));

    final Either<Failure, Unit> result = await _confirmProposal(proposalId);
    _inFlight.remove(proposalId);
    if (isClosed) return;

    result.fold(
      (Failure f) {
        final String reason = f is NetworkFailure
            ? ChatErrorReason.proposalMaybeSaved
            : mapFailureToMessage(f, fallback: ChatErrorReason.proposalSaveFailed);
        emit(_setProposal(
            state as ChatLoaded,
            proposalId,
            (AiProposal p) => p.copyWith(
                  outcome: ProposalOutcome.pending,
                  failureReason: reason,
                )));
      },
      (_) {
        emit(_setProposal(state as ChatLoaded, proposalId,
                (AiProposal p) => p.copyWith(outcome: ProposalOutcome.confirmed, clearFailure: true))
            .copyWith(actionNotice: ChatActionNotice.done));
      },
    );
  }

  /// Mark a proposal as [saving], call reject, then commit or revert.
  Future<void> rejectProposal(String proposalId) async {
    final ChatState current = state;
    if (current is! ChatLoaded) return;
    if (!_inFlight.add(proposalId)) return;

    emit(_setProposal(
        current, proposalId, (AiProposal p) => p.copyWith(outcome: ProposalOutcome.saving, clearFailure: true)));

    final Either<Failure, Unit> result = await _rejectProposal(proposalId);
    _inFlight.remove(proposalId);
    if (isClosed) return;

    result.fold(
      (Failure f) {
        final String reason = mapFailureToMessage(f, fallback: ChatErrorReason.proposalCancelFailed);
        emit(_setProposal(
            state as ChatLoaded,
            proposalId,
            (AiProposal p) => p.copyWith(
                  outcome: ProposalOutcome.pending,
                  failureReason: reason,
                )));
      },
      (_) {
        emit(_setProposal(state as ChatLoaded, proposalId,
                (AiProposal p) => p.copyWith(outcome: ProposalOutcome.rejected, clearFailure: true))
            .copyWith(actionNotice: ChatActionNotice.cancelled));
      },
    );
  }

  void dismissNotice() {
    if (state is ChatLoaded) {
      emit((state as ChatLoaded).copyWith(clearNotice: true));
    }
  }

  void startNewChat() {
    _cancelStream();
    _conversationId = null;
    emit(const ChatLoaded(<ChatMessage>[]));
  }

  void restoreConversation(String conversationId, List<ChatMessage> messages) {
    _cancelStream();
    _conversationId = conversationId;
    emit(ChatLoaded(messages, scrollToBottom: true));
  }

  @override
  Future<void> close() async {
    _idleTimer?.cancel();
    await _cancelStream();
    return super.close();
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  Future<void> _cancelStream() async {
    _turn++;
    _idleTimer?.cancel();
    await _streamSub?.cancel();
    _streamSub = null;
  }

  void _setStreaming(String assistantId) {
    final ChatState cur = state;
    if (cur is! ChatLoaded) return;
    final int idx = cur.messages.indexWhere((ChatMessage m) => m.id == assistantId);
    if (idx == -1) return;
    final ChatMessage updated = cur.messages[idx].copyWith(streamStatus: ChatStreamStatus.streaming);
    emit(cur.upsertMessage(updated).copyWith(streaming: true));
  }

  void _markInterrupted(String assistantId, String reason) {
    if (isClosed) return;
    final ChatState cur = state;
    if (cur is! ChatLoaded) return;
    final int idx = cur.messages.indexWhere((ChatMessage m) => m.id == assistantId);
    if (idx == -1) return;
    // Keep whatever partial answer arrived; just change status.
    final ChatMessage interrupted = cur.messages[idx].copyWith(streamStatus: ChatStreamStatus.error);
    emit(cur.upsertMessage(interrupted).copyWith(
          sending: false,
          streaming: false,
          clearStreamingTurnId: true,
          sendError: reason,
        ));
  }

  void _setErrorReason(String assistantId, String reason) {
    if (isClosed) return;
    final ChatState cur = state;
    if (cur is! ChatLoaded) return;
    final int idx = cur.messages.indexWhere((ChatMessage m) => m.id == assistantId);
    if (idx == -1) return;
    final ChatMessage errMsg = cur.messages[idx].copyWith(streamStatus: ChatStreamStatus.error);
    emit(cur.upsertMessage(errMsg).copyWith(
          sending: false,
          streaming: false,
          clearStreamingTurnId: true,
          sendError: reason,
        ));
  }

  void _applyEvent(String assistantId, AiStreamEvent event) {
    if (isClosed) return;
    final ChatState cur = state;
    if (cur is! ChatLoaded) return;
    final int idx = cur.messages.indexWhere((ChatMessage m) => m.id == assistantId);
    if (idx == -1) return;
    final ChatMessage msg = cur.messages[idx];

    switch (event) {
      case AiStreamAliveEvent():
      case AiStreamRunEvent():
        break;

      case AiStreamStepEvent(:final AgentStep step):
        final List<AgentStep> steps = List<AgentStep>.of(msg.steps);
        final int si = steps.indexWhere((AgentStep s) => s.id == step.id);
        if (si == -1) {
          steps.add(step);
        } else {
          steps[si] = step;
        }
        emit(cur.upsertMessage(msg.copyWith(steps: steps)));

      case AiStreamPlanEvent(:final AgentPlan plan):
        emit(cur.upsertMessage(msg.copyWith(plan: plan)));

      case AiStreamAnswerDeltaEvent(:final String delta):
        emit(cur.upsertMessage(msg.copyWith(content: msg.content + delta)));

      case AiStreamProposalEvent(:final AiProposal proposal):
        final List<AiProposal> proposals = List<AiProposal>.of(msg.proposals);
        if (!proposals.any((AiProposal p) => p.id == proposal.id)) {
          proposals.add(proposal);
        }
        emit(cur.upsertMessage(msg.copyWith(proposals: proposals)));

      case AiStreamDoneEvent():
        final AiStreamDoneEvent done = event;
        if (done.conversationId != null) {
          _conversationId = done.conversationId;
        }
        final ChatMessage finished = msg.copyWith(
          streamStatus: ChatStreamStatus.done,
          citations: done.citations,
          suggestions: done.suggestions,
          charts: done.charts,
        );
        emit(cur.upsertMessage(finished).copyWith(
              sending: false,
              streaming: false,
              clearStreamingTurnId: true,
            ));

      case AiStreamErrorEvent(:final String message):
        _setErrorReason(assistantId, message.isNotEmpty ? message : ChatErrorReason.streamServerError);
    }
  }

  Future<void> _fallbackAsk({
    required String text,
    required String locale,
    required List<ChatMessage> history,
    required ChatMessage userMsg,
    required String assistantId,
  }) async {
    if (isClosed) return;
    final int turn = _turn;
    final Either<Failure, AiAskResult> result = await _askAi(AskAiParams(
      question: text,
      conversationId: _conversationId,
      history: history,
      locale: locale,
    ));
    if (isClosed || turn != _turn) return;

    result.fold(
      (Failure f) {
        final ChatState cur = state;
        if (cur is! ChatLoaded) return;
        final int idx = cur.messages.indexWhere((ChatMessage m) => m.id == assistantId);
        if (idx != -1) {
          final ChatMessage errMsg = cur.messages[idx].copyWith(streamStatus: ChatStreamStatus.error);
          emit(cur.upsertMessage(errMsg).copyWith(
                sending: false,
                streaming: false,
                clearStreamingTurnId: true,
                sendError: mapFailureToMessage(f, fallback: ChatErrorReason.streamServerError),
              ));
        }
      },
      (AiAskResult res) {
        _conversationId = res.conversationId.isNotEmpty ? res.conversationId : _conversationId;
        final ChatState cur = state;
        if (cur is! ChatLoaded) return;
        final int idx = cur.messages.indexWhere((ChatMessage m) => m.id == assistantId);
        if (idx == -1) return;
        final ChatMessage replacement = ChatMessage(
          id: assistantId,
          role: ChatRole.assistant,
          content: res.message.content,
          createdAt: res.message.createdAt,
          proposals: res.message.proposals,
          charts: res.message.charts,
          streamStatus: ChatStreamStatus.done,
        );
        emit(cur.upsertMessage(replacement).copyWith(
              sending: false,
              streaming: false,
              clearStreamingTurnId: true,
            ));
      },
    );
  }

  /// Apply [transform] to the proposal with [proposalId] in every message.
  ChatLoaded _setProposal(ChatLoaded state, String proposalId, AiProposal Function(AiProposal) transform) {
    final List<ChatMessage> updated = state.messages.map((ChatMessage m) {
      if (m.proposals.isEmpty) return m;
      bool changed = false;
      final List<AiProposal> next = m.proposals.map((AiProposal p) {
        if (p.id != proposalId) return p;
        changed = true;
        return transform(p);
      }).toList(growable: false);
      return changed ? m.copyWith(proposals: next) : m;
    }).toList(growable: false);
    return state.copyWith(messages: updated);
  }

  /// Decide whether to fall back to /ai/ask or show a real error.
  _StreamErrorDecision _decideOnError(Object err) {
    if (err is BackendApiException) {
      return switch (err.statusCode) {
        401 || 403 => const _SedError(ChatErrorReason.streamErrorAuth),
        402 => const _SedError(ChatErrorReason.streamErrorPayment),
        429 => const _SedError(ChatErrorReason.streamErrorRate),
        400 => _SedError(err.message.isNotEmpty ? err.message : ChatErrorReason.streamErrorValidation),
        404 => const _SedFallback(),
        _ => const _SedFallback(),
      };
    }
    return const _SedFallback();
  }
}

/// Internal decision for the error handler in send().
sealed class _StreamErrorDecision {
  const _StreamErrorDecision();
}

/// Fall through to the /ai/ask fallback.
class _SedFallback extends _StreamErrorDecision {
  const _SedFallback();
}

/// Show this error directly; do not fall back.
class _SedError extends _StreamErrorDecision {
  final String reason;
  const _SedError(this.reason);
}

/// Typed error reason codes — resolved to l10n strings in the view.
abstract final class ChatErrorReason {
  static const String streamInterrupted = '__stream_interrupted__';
  static const String streamTimedOut = '__stream_timed_out__';
  static const String streamServerError = '__stream_server_error__';
  static const String streamErrorAuth = '__stream_error_auth__';
  static const String streamErrorPayment = '__stream_error_payment__';
  static const String streamErrorRate = '__stream_error_rate__';
  static const String streamErrorValidation = '__stream_error_validation__';
  static const String proposalMaybeSaved = '__proposal_maybe_saved__';
  static const String proposalSaveFailed = '__proposal_save_failed__';
  static const String proposalCancelFailed = '__proposal_cancel_failed__';
}
