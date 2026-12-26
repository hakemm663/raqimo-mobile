import '../../../core/api/backend_api_client.dart';
import '../domain/entities/task_comment.dart';

/// REST calls for task comments: GET/POST /work/tasks/{id}/comments,
/// DELETE /work/comments/{id}.
class TaskCommentRemoteDataSource {
  const TaskCommentRemoteDataSource(this._c);
  final BackendApiClient _c;

  /// The server sends the table's own columns and no author name.
  TaskComment _comment(Map<String, dynamic> c) => TaskComment(
        id: c['id'] as String,
        body: c['body'] as String? ?? '',
        authorId: c['author_user_id'] as String? ?? '',
        createdAt: DateTime.tryParse(c['created_at'] as String? ?? '')?.toLocal() ?? DateTime.now(),
        parentCommentId: c['parent_comment_id'] as String?,
        mentions: (c['mentions'] as List<dynamic>? ?? const <dynamic>[]).whereType<String>().toList(),
      );

  Future<List<TaskComment>> comments(String taskId) async =>
      (await _c.getAll('/work/tasks/$taskId/comments'))
          .map((e) => _comment(e as Map<String, dynamic>))
          .toList();

  Future<TaskComment> addComment(
    String taskId, {
    required String body,
    String? parentCommentId,
    List<String> mentions = const <String>[],
  }) async =>
      _comment(await _c.post('/work/tasks/$taskId/comments', body: <String, dynamic>{
        'body': body,
        if (parentCommentId != null) 'parentCommentId': parentCommentId,
        if (mentions.isNotEmpty) 'mentions': mentions,
      }) as Map<String, dynamic>);

  Future<TaskComment> updateComment(String commentId, {required String body}) async =>
      _comment(await _c.patch('/work/comments/$commentId',
          body: <String, dynamic>{'body': body}) as Map<String, dynamic>);

  Future<void> deleteComment(String commentId) =>
      _c.delete('/work/comments/$commentId');
}
