import '../domain/entities/post_activity.dart';
import '../domain/entities/post_comment.dart';

Iterable<Map<String, dynamic>> _rows(dynamic v) =>
    v is List<dynamic> ? v.whereType<Map<String, dynamic>>() : const <Map<String, dynamic>>[];
int? _int(dynamic v) => (v as num?)?.toInt();
String? _text(dynamic v) => v is String && v.trim().isNotEmpty ? v.trim() : null;
DateTime? _time(dynamic v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;

SocialActivity socialActivityFromJson(Map<String, dynamic> j) {
  final Map<String, dynamic> t = j['totals'] as Map<String, dynamic>? ?? const <String, dynamic>{};
  return SocialActivity(
    days: _int(j['days']) ?? 30,
    channels: _rows(j['channels']).map(_channel).toList(),
    totals: (
      views: _int(t['views']),
      reach: _int(t['reach']),
      likes: _int(t['likes']),
      comments: _int(t['comments']),
      shares: _int(t['shares']),
      saves: _int(t['saves']),
    ),
    posts: _rows(j['posts']).map(_post).toList(),
  );
}

PostChannel _channel(Map<String, dynamic> j) => PostChannel(
      id: j['id'] as String,
      instagram: j['platform'] == 'instagram',
      name: j['name'] as String? ?? '',
      mode: CommentMode.values.asNameMap()[j['comment_mode']] ?? CommentMode.off,
      followers: _int(j['followers']),
      followersGained: _int(j['followersGained']),
      missing: <String>{...(j['missing'] as List<dynamic>? ?? const <dynamic>[]).whereType<String>()},
      problem: _text(j['problem']),
    );

PostKind _kind(dynamic v) => PostKind.values.asNameMap()[v] ?? PostKind.post;

PostStats _post(Map<String, dynamic> j) => PostStats(
      id: j['id'] as String,
      channelId: j['channel_id'] as String,
      externalId: j['external_id'] as String,
      kind: _kind(j['kind']),
      postedAt: _time(j['posted_at']) ?? DateTime.now(),
      likes: _int(j['likes']) ?? 0,
      comments: _int(j['comments']) ?? 0,
      caption: _text(j['caption']),
      permalink: _text(j['permalink']),
      pictureUrl: _text(j['picture_url']),
      shares: _int(j['shares']),
      saves: _int(j['saves']),
      views: _int(j['views']),
      reach: _int(j['reach']),
      clicks: _int(j['clicks']),
      follows: _int(j['follows']),
    );

CommentPage commentPageFromJson(Map<String, dynamic> j) => (
      comments: _rows(j['comments']).map(postCommentFromJson).toList(),
      waiting: _int(j['waiting']) ?? 0,
      more: j['more'] == true,
    );

PostComment postCommentFromJson(Map<String, dynamic> j) {
  final Map<String, dynamic> post = j['post'] as Map<String, dynamic>? ?? const <String, dynamic>{};
  return PostComment(
    id: j['id'] as String,
    channelId: j['channel_id'] as String,
    author: _text(j['author_name']),
    body: j['body'] as String? ?? '',
    at: _time(j['commented_at']) ?? DateTime.now(),
    status: switch (j['status']) {
      'working' => CommentStatus.working,
      'draft' => CommentStatus.draft,
      'replied' => CommentStatus.replied,
      'done' => CommentStatus.closed,
      _ => CommentStatus.fresh,
    },
    hidden: j['hidden'] == true,
    reply: _text(j['reply_body']),
    byAi: j['reply_author'] == 'ai',
    repliedAt: _time(j['replied_at']),
    note: _text(j['note']),
    postCaption: _text(post['caption']),
    postPicture: _text(post['picture_url']),
    postLink: _text(post['permalink']),
  );
}
