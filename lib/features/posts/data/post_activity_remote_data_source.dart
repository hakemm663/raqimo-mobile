import '../../../core/api/api_response.dart';
import '../../../core/api/backend_api_client.dart';
import '../domain/entities/post_activity.dart';
import '../domain/entities/post_comment.dart';
import 'post_activity_model.dart';

/// /social/activity and /social/comments (comments.controller.ts).
class PostActivityRemoteDataSource {
  const PostActivityRemoteDataSource(this._c);
  final BackendApiClient _c;

  Future<SocialActivity> activity(int days) async =>
      socialActivityFromJson(unwrapObject(await _c.get('/social/activity', query: <String, String?>{'days': '$days'})));

  Future<void> sync() => _c.post('/social/activity/sync');

  Future<void> setMode(String channelId, CommentMode mode) =>
      _c.patch('/social/channels/$channelId', body: <String, dynamic>{'commentMode': mode.name});

  Future<CommentPage> comments(CommentQuery q, {DateTime? before}) async =>
      commentPageFromJson(unwrapObject(await _c.get('/social/comments', query: <String, String?>{
        'status': q.filter.name,
        if (q.postId != null) 'postId': q.postId,
        if (q.channelId != null) 'channelId': q.channelId,
        if (before != null) 'before': before.toUtc().toIso8601String(),
      })));

  Future<PostComment> reply(String id, String text) => _post(id, 'reply', <String, dynamic>{'text': text});
  Future<PostComment> suggest(String id) => _post(id, 'suggest');
  Future<PostComment> hide(String id, {required bool hidden}) => _post(id, 'hide', <String, dynamic>{'hidden': hidden});
  Future<PostComment> close(String id) async => postCommentFromJson(
      unwrapObject(await _c.patch('/social/comments/$id', body: const <String, dynamic>{'status': 'done'})));

  Future<PostComment> _post(String id, String what, [Map<String, dynamic>? body]) async =>
      postCommentFromJson(unwrapObject(await _c.post('/social/comments/$id/$what', body: body)));
}
