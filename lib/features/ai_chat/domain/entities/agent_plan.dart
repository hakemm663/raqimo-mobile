/// The agent's multi-step plan for a complex request.
/// Sent as the stream's `plan` event.
class AgentPlan {
  final String id;
  final String intent;
  final List<AgentPlanStep> steps;

  const AgentPlan({required this.id, required this.intent, required this.steps});
}

class AgentPlanStep {
  final int n;
  final String text;
  final String? tool;

  const AgentPlanStep({required this.n, required this.text, this.tool});
}
