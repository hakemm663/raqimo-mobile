import '../../domain/entities/ai_conversation.dart';

class AiConversationModel {
  static AiConversation fromJson(Map<String, dynamic> json) => AiConversation(
        id: json['id'] as String,
        title: (json['title'] as String?) ?? 'Chat',
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ?? DateTime.now(),
        updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ?? DateTime.now(),
      );

  static List<AiConversation> listFromJson(dynamic raw) {
    if (raw is List<dynamic>) {
      return raw.whereType<Map<String, dynamic>>().map(fromJson).toList(growable: false);
    }
    if (raw is Map<String, dynamic> && raw['conversations'] is List<dynamic>) {
      return (raw['conversations'] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(fromJson)
          .toList(growable: false);
    }
    return const <AiConversation>[];
  }
}
