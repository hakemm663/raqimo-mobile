/// One step an agent tool call makes while answering a question.
/// Sent as the stream's `step` event; also present in the final `done` event.
class AgentStep {
  final String id;
  final AgentStepKind kind;
  final String label;
  final AgentStepStatus status;
  final int? durationMs;
  final String? summary;
  final String? errorMessage;

  const AgentStep({
    required this.id,
    required this.kind,
    required this.label,
    required this.status,
    this.durationMs,
    this.summary,
    this.errorMessage,
  });

  AgentStep copyWith({
    AgentStepStatus? status,
    int? durationMs,
    String? summary,
    String? errorMessage,
  }) =>
      AgentStep(
        id: id,
        kind: kind,
        label: label,
        status: status ?? this.status,
        durationMs: durationMs ?? this.durationMs,
        summary: summary ?? this.summary,
        errorMessage: errorMessage ?? this.errorMessage,
      );
}

enum AgentStepKind { read, action, answer }

enum AgentStepStatus { prepared, running, done, error }
