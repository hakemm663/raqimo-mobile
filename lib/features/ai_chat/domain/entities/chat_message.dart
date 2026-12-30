import 'agent_plan.dart';
import 'agent_step.dart';
import 'answer_chart.dart';
import 'citation.dart';

export 'agent_plan.dart';
export 'agent_step.dart';
export 'answer_chart.dart';
export 'citation.dart';

enum ChatRole { user, assistant }

/// Category for a proposed action — matches the tool names from the backend.
enum ProposalKind { invoice, expense, payment, task, customer, product, order, other }

/// Streaming lifecycle of an assistant turn.
enum ChatStreamStatus {
  /// Stream not yet started (optimistic placeholder).
  pending,

  /// Stream is in progress — partial answer accumulating.
  streaming,

  /// Stream completed successfully.
  done,

  /// Stream completed with an error.
  error,

  /// User cancelled with the Stop button.
  aborted,
}

/// A write action the AI proposes but has NOT executed.
class AiProposal {
  final String id;
  final ProposalKind kind;

  /// Backend-authored, money-accurate summary (never recomputed on client).
  final String? summary;
  final List<String> problems;

  /// Whether the action has been confirmed, cancelled, or is pending.
  final ProposalOutcome outcome;

  /// Set when a confirm/reject API call fails so the card can show the reason.
  final String? failureReason;

  /// Raw fields from the proposal event for detailed display.
  final Map<String, dynamic>? fields;

  const AiProposal({
    required this.id,
    required this.kind,
    this.summary,
    this.problems = const <String>[],
    this.outcome = ProposalOutcome.pending,
    this.failureReason,
    this.fields,
  });

  bool get canAct => outcome == ProposalOutcome.pending;
  bool get canConfirm => problems.isEmpty && canAct;

  AiProposal copyWith({
    ProposalOutcome? outcome,
    String? failureReason,
    Map<String, dynamic>? fields,
    bool clearFailure = false,
  }) =>
      AiProposal(
        id: id,
        kind: kind,
        summary: summary,
        problems: problems,
        outcome: outcome ?? this.outcome,
        failureReason: clearFailure ? null : (failureReason ?? this.failureReason),
        fields: fields ?? this.fields,
      );
}

enum ProposalOutcome { pending, saving, confirmed, rejected }

/// One turn in the AI chat. User turns always have [streamStatus] = done.
/// Assistant turns evolve from [pending] → [streaming] → [done/error/aborted].
class ChatMessage {
  final String id;
  final ChatRole role;

  /// The answer text. During streaming this is the partial text accumulated
  /// so far. After done it is the full text.
  final String content;

  final List<AiProposal> proposals;
  final DateTime createdAt;

  // ── streaming parts ──────────────────────────────────────────────────────
  final ChatStreamStatus streamStatus;
  final List<AgentStep> steps;
  final AgentPlan? plan;
  final List<Citation> citations;

  /// Up to 3 follow-up question chips from the backend.
  final List<String> suggestions;

  /// Bars under the answer. A saved chat does not keep them.
  final List<AnswerChart> charts;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
    this.proposals = const <AiProposal>[],
    this.streamStatus = ChatStreamStatus.done,
    this.steps = const <AgentStep>[],
    this.plan,
    this.citations = const <Citation>[],
    this.suggestions = const <String>[],
    this.charts = const <AnswerChart>[],
  });

  ChatMessage copyWith({
    String? content,
    List<AiProposal>? proposals,
    ChatStreamStatus? streamStatus,
    List<AgentStep>? steps,
    AgentPlan? plan,
    bool clearPlan = false,
    List<Citation>? citations,
    List<String>? suggestions,
    List<AnswerChart>? charts,
  }) =>
      ChatMessage(
        id: id,
        role: role,
        content: content ?? this.content,
        createdAt: createdAt,
        proposals: proposals ?? this.proposals,
        streamStatus: streamStatus ?? this.streamStatus,
        steps: steps ?? this.steps,
        plan: clearPlan ? null : (plan ?? this.plan),
        citations: citations ?? this.citations,
        suggestions: suggestions ?? this.suggestions,
        charts: charts ?? this.charts,
      );
}
