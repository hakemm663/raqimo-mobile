import '../../domain/entities/ai_ask_result.dart';
import '../../domain/entities/chat_message.dart';

/// Parses the POST /ai/ask response into an [AiAskResult].
///
/// Backend contract (see backend AiService.ask):
///  - answer:   { type:'answer',   answer, conversationId, ... }
///  - proposal: { type:'proposal', message, proposals:[{id,tool,arguments,summary,problems}], conversationId }
///
/// The raw `tool` and `arguments` are intentionally dropped here: only the
/// backend-authored, localized [AiProposal.summary] and [AiProposal.problems]
/// cross into the domain/UI. `tool` is folded into a coarse [ProposalKind]
/// for icon/heading selection only.
class AiAskResultModel {
  static ProposalKind _kindFromTool(String? tool) => switch (tool) {
        'create_invoice' || 'edit_invoice' || 'void_invoice' => ProposalKind.invoice,
        'record_expense' => ProposalKind.expense,
        'record_payment' => ProposalKind.payment,
        _ => ProposalKind.other,
      };

  static AiAskResult fromJson(Map<String, dynamic> json) {
    final String conversationId = (json['conversationId'] as String?) ?? '';
    final String id = 'assistant-${DateTime.now().microsecondsSinceEpoch}';

    if (json['type'] == 'proposal') {
      final List<dynamic> raw = json['proposals'] as List<dynamic>? ?? <dynamic>[];
      final List<AiProposal> proposals = raw.map((dynamic p) {
        final Map<String, dynamic> m = (p as Map).cast<String, dynamic>();
        return AiProposal(
          id: m['id'] as String,
          kind: _kindFromTool(m['tool'] as String?),
          summary: m['summary'] as String?,
          problems: (m['problems'] as List<dynamic>? ?? const <dynamic>[])
              .map((dynamic e) => e.toString())
              .toList(growable: false),
        );
      }).toList(growable: false);

      return AiAskResult(
        conversationId: conversationId,
        message: ChatMessage(
          id: id,
          role: ChatRole.assistant,
          content: (json['message'] as String?) ?? '',
          proposals: proposals,
          charts: answerCharts(json['charts']),
          createdAt: DateTime.now(),
        ),
      );
    }

    // Pure text answer.
    return AiAskResult(
      conversationId: conversationId,
      message: ChatMessage(
        id: id,
        role: ChatRole.assistant,
        content: (json['answer'] as String?) ?? '(empty response)',
        charts: answerCharts(json['charts']),
        createdAt: DateTime.now(),
      ),
    );
  }
}
