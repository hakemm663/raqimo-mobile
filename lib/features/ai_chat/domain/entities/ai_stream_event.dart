import 'dart:convert';

import 'chat_message.dart';

/// Typed representation of one SSE event from `/ai/ask/stream`.
/// Unknown event types are dropped by [fromSse]; the caller never sees null.
sealed class AiStreamEvent {}

/// The server is still working; it has nothing new to show.
class AiStreamAliveEvent extends AiStreamEvent {}

class AiStreamRunEvent extends AiStreamEvent {
  final String runId;
  AiStreamRunEvent(this.runId);
}

class AiStreamStepEvent extends AiStreamEvent {
  final AgentStep step;
  AiStreamStepEvent(this.step);
}

class AiStreamPlanEvent extends AiStreamEvent {
  final AgentPlan plan;
  AiStreamPlanEvent(this.plan);
}

class AiStreamAnswerDeltaEvent extends AiStreamEvent {
  final String delta;
  AiStreamAnswerDeltaEvent(this.delta);
}

class AiStreamProposalEvent extends AiStreamEvent {
  final AiProposal proposal;
  AiStreamProposalEvent(this.proposal);
}

class AiStreamDoneEvent extends AiStreamEvent {
  /// Final citations and suggestions from the `done` envelope.
  final List<Citation> citations;
  final List<String> suggestions;
  final String? conversationId;
  final List<AnswerChart> charts;
  AiStreamDoneEvent({
    this.citations = const <Citation>[],
    this.suggestions = const <String>[],
    this.conversationId,
    this.charts = const <AnswerChart>[],
  });
}

class AiStreamErrorEvent extends AiStreamEvent {
  final String code;
  final String message;
  AiStreamErrorEvent({required this.code, required this.message});
}

// ── Parsers ──────────────────────────────────────────────────────────────────

AiStreamEvent? fromSse(String eventName, String data) {
  final dynamic raw;
  try {
    raw = jsonDecode(data);
  } catch (_) {
    return null;
  }
  if (raw is! Map<String, dynamic>) return null;

  switch (eventName) {
    case 'run':
      final String? id = raw['runId'] as String?;
      if (id == null) return null;
      return AiStreamRunEvent(id);

    case 'step':
      final String? id = raw['id'] as String?;
      final String? label = raw['label'] as String?;
      final String? statusStr = raw['status'] as String?;
      if (id == null || label == null) return null;
      return AiStreamStepEvent(AgentStep(
        id: id,
        kind: _stepKind(raw['kind'] as String?),
        label: label,
        status: _stepStatus(statusStr),
        durationMs: (raw['durationMs'] as num?)?.toInt(),
        summary: raw['summary'] as String?,
        errorMessage: (raw['error'] as Map<String, dynamic>?)?['message'] as String?,
      ));

    case 'plan':
      final String? id = raw['id'] as String?;
      final String? intent = raw['intent'] as String?;
      final List<dynamic>? rawSteps = raw['steps'] as List<dynamic>?;
      if (id == null || intent == null || rawSteps == null) return null;
      return AiStreamPlanEvent(AgentPlan(
        id: id,
        intent: intent,
        steps: rawSteps
            .whereType<Map<String, dynamic>>()
            .map((Map<String, dynamic> s) => AgentPlanStep(
                  n: (s['n'] as num?)?.toInt() ?? 0,
                  text: (s['text'] as String?) ?? '',
                  tool: s['tool'] as String?,
                ))
            .toList(growable: false),
      ));

    case 'answer':
      final String? delta = raw['delta'] as String?;
      if (delta == null) return null;
      return AiStreamAnswerDeltaEvent(delta);

    case 'proposal':
      final String? id = raw['id'] as String?;
      final String? tool = raw['tool'] as String?;
      if (id == null || tool == null) return null;
      return AiStreamProposalEvent(AiProposal(
        id: id,
        kind: _proposalKind(tool),
        summary: raw['summary'] as String?,
        problems: (raw['problems'] as List<dynamic>? ?? const <dynamic>[])
            .map((dynamic e) => e.toString())
            .toList(growable: false),
        fields: raw['fields'] as Map<String, dynamic>?,
      ));

    case 'done':
      return AiStreamDoneEvent(
        conversationId: raw['conversationId'] as String?,
        citations: _parseCitations(raw['citations']),
        suggestions: _parseSuggestions(raw['suggestions']),
        charts: answerCharts(raw['charts']),
      );

    case 'error':
      return AiStreamErrorEvent(
        code: (raw['code'] as String?) ?? 'ai_error',
        message: (raw['message'] as String?) ?? '',
      );

    default:
      return null;
  }
}

AgentStepKind _stepKind(String? k) => switch (k) {
      'read' => AgentStepKind.read,
      'action' => AgentStepKind.action,
      'answer' => AgentStepKind.answer,
      _ => AgentStepKind.read,
    };

AgentStepStatus _stepStatus(String? s) => switch (s) {
      'running' => AgentStepStatus.running,
      'done' => AgentStepStatus.done,
      'error' => AgentStepStatus.error,
      _ => AgentStepStatus.prepared,
    };

ProposalKind _proposalKind(String tool) => switch (tool) {
      'create_invoice' || 'edit_invoice' || 'void_invoice' => ProposalKind.invoice,
      'record_expense' => ProposalKind.expense,
      'record_payment' || 'create_payment' => ProposalKind.payment,
      'create_task' || 'update_task' => ProposalKind.task,
      'create_customer' || 'update_customer' => ProposalKind.customer,
      'create_product' || 'update_product' => ProposalKind.product,
      'create_order' || 'update_order' => ProposalKind.order,
      _ => ProposalKind.other,
    };

List<Citation> _parseCitations(dynamic raw) {
  if (raw is! List<dynamic>) return const <Citation>[];
  return raw
      .whereType<Map<String, dynamic>>()
      .where((Map<String, dynamic> c) => c['id'] != null && c['title'] != null)
      .map((Map<String, dynamic> c) => Citation(
            id: c['id'] as String,
            title: c['title'] as String,
            href: (c['href'] as String?) ?? '',
          ))
      .toList(growable: false);
}

List<String> _parseSuggestions(dynamic raw) {
  if (raw is! List<dynamic>) return const <String>[];
  return raw.whereType<String>().where((String s) => s.trim().isNotEmpty).take(3).toList(growable: false);
}
