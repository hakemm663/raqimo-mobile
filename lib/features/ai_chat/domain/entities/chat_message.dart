enum ChatRole { user, assistant }

/// A write action the AI proposes but has NOT executed. The backend stores
/// it as `pending` and only runs it after the user confirms via
/// POST /ai/confirm/:id — so the client shows it as a confirm/reject card.
class AiProposal {
  final String id;
  final String tool; // create_invoice | record_expense | record_payment
  final Map<String, dynamic> arguments;

  const AiProposal({
    required this.id,
    required this.tool,
    required this.arguments,
  });
}

/// One turn in the AI Accountant conversation. Assistant turns may carry
/// [proposals] (empty for a plain text answer); user turns never do.
class ChatMessage {
  final String id;
  final ChatRole role;
  final String content;
  final List<AiProposal> proposals;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
    this.proposals = const <AiProposal>[],
  });
}
