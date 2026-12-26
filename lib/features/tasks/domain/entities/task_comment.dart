// Task comment entities (pure Dart — no Flutter imports).

class TaskComment {
  const TaskComment({
    required this.id,
    required this.body,
    required this.authorId,
    required this.createdAt,
    this.authorName,
    this.parentCommentId,
    this.mentions = const <String>[],
  });
  final String id;
  final String body;
  final String authorId;
  final String? authorName;
  final DateTime createdAt;
  final String? parentCommentId;
  final List<String> mentions; // userIds

  bool get isReply => parentCommentId != null;
}
