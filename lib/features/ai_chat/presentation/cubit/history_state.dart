import '../../../../core/error/failures.dart';
import '../../domain/entities/ai_conversation.dart';

enum HistoryAge { today, yesterday, week, month, older }

sealed class HistoryState {
  const HistoryState();
}

class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

class HistoryError extends HistoryState {
  final Failure failure;
  const HistoryError(this.failure);
}

class HistoryLoaded extends HistoryState {
  final List<AiConversation> conversations;
  final String query;

  const HistoryLoaded(this.conversations, {this.query = ''});

  List<AiConversation> get filtered {
    if (query.trim().isEmpty) return conversations;
    final String q = query.toLowerCase();
    return conversations
        .where((AiConversation c) => c.title.toLowerCase().contains(q))
        .toList(growable: false);
  }

  /// Newest first, under the headings of the panel. Empty ones are left out.
  Map<HistoryAge, List<AiConversation>> groups(DateTime now) {
    final List<AiConversation> sorted = List<AiConversation>.of(filtered)
      ..sort((AiConversation a, AiConversation b) => b.updatedAt.compareTo(a.updatedAt));
    final Map<HistoryAge, List<AiConversation>> out = <HistoryAge, List<AiConversation>>{};
    for (final AiConversation c in sorted) {
      final DateTime at = c.updatedAt.toLocal();
      final int days = DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(at.year, at.month, at.day)).inDays;
      final HistoryAge age = days <= 0
          ? HistoryAge.today
          : days == 1
              ? HistoryAge.yesterday
              : days <= 7
                  ? HistoryAge.week
                  : days <= 30
                      ? HistoryAge.month
                      : HistoryAge.older;
      (out[age] ??= <AiConversation>[]).add(c);
    }
    return out;
  }

  HistoryLoaded copyWith({List<AiConversation>? conversations, String? query}) =>
      HistoryLoaded(
        conversations ?? this.conversations,
        query: query ?? this.query,
      );
}
