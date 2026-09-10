import '../../domain/entities/ai_ask_result.dart';
import '../../domain/entities/chat_message.dart';

/// Parses the POST /ai/ask response into an [AiAskResult].
///
/// Backend contract (see backend AiService.ask):
///  - answer:   { type:'answer',   answer, conversationId, ... }
///  - proposal: { type:'proposal', message, proposals:[{id,tool,arguments}], conversationId }
class AiAskResultModel {
  static AiAskResult fromJson(Map<String, dynamic> json) {
    final String conversationId = (json['conversationId'] as String?) ?? '';
    final String id = 'assistant-${DateTime.now().microsecondsSinceEpoch}';

    if (json['type'] == 'proposal') {
      final List<dynamic> raw = json['proposals'] as List<dynamic>? ?? <dynamic>[];
      final List<AiProposal> proposals = raw.map((dynamic p) {
        final Map<String, dynamic> m = (p as Map).cast<String, dynamic>();
        return AiProposal(
          id: m['id'] as String,
          tool: (m['tool'] as String?) ?? 'unknown',
          arguments: (m['arguments'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{},
        );
      }).toList(growable: false);

      return AiAskResult(
        conversationId: conversationId,
        message: ChatMessage(
          id: id,
          role: ChatRole.assistant,
          content: (json['message'] as String?) ?? '',
          proposals: proposals,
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
        createdAt: DateTime.now(),
      ),
    );
  }
}
