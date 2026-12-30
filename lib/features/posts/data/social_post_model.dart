import 'dart:convert';

import '../domain/entities/post_activity.dart';
import '../domain/entities/social_post.dart';

String? _text(Object? v) => switch (v) { final String s when s.trim().isNotEmpty => s, _ => null };
DateTime? _time(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
List<Map<String, dynamic>> _rows(Object? v) =>
    v is List ? v.whereType<Map<String, dynamic>>().toList() : const <Map<String, dynamic>>[];

PostKind _kind(Object? v) => PostKind.values.asNameMap()[v] ?? PostKind.post;

SocialPost socialPostFromJson(Map<String, dynamic> j) {
  final Object? creative = j['creative'];
  return SocialPost(
    id: j['id'] as String,
    kind: _kind(j['format']),
    status: switch (j['status']) {
      'scheduled' => PostStatus.scheduled,
      'publishing' => PostStatus.publishing,
      'published' => PostStatus.published,
      'partly_failed' => PostStatus.partlyFailed,
      'failed' => PostStatus.failed,
      _ => PostStatus.draft,
    },
    createdAt: _time(j['created_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    caption: _text(j['caption']),
    mediaUrl: _text(j['media_url']),
    coverUrl: _text(j['cover_url']),
    linkUrl: _text(j['link_url']),
    channelIds:
        j['channel_ids'] is List ? (j['channel_ids'] as List<dynamic>).whereType<String>().toList() : const <String>[],
    scheduledAt: _time(j['scheduled_at']),
    publishedAt: _time(j['published_at']),
    results: <PageResult>[
      for (final Map<String, dynamic> r in _rows(j['results']))
        PageResult(
          channelId: '${r['channelId']}',
          status: PageResultStatus.values.asNameMap()[r['status']] ?? PageResultStatus.processing,
          link: _text(r['url']),
          reason: _text(r['error']),
        ),
    ],
    byAi: j['source'] == 'ai',
    suggestedDay: creative is Map<String, dynamic> ? _time(creative['publish_on']) : null,
  );
}

Map<String, dynamic> postContentToJson(PostContent c) => <String, dynamic>{
      'format': c.kind.name,
      // A Story has no text; Meta would drop it.
      'caption': c.kind == PostKind.story ? '' : c.caption.trim(),
      'mediaUrl': c.mediaUrl,
      'coverUrl': c.coverUrl,
      'channelIds': c.channelIds,
    };

Map<String, dynamic> unfinishedToJson(UnfinishedPost p) => <String, dynamic>{
      ...postContentToJson(p.content),
      'caption': p.content.caption,
      'postId': p.postId,
      'videoLost': p.videoLost,
      'startedAt': p.startedAt.toUtc().toIso8601String(),
    };

UnfinishedPost? unfinishedFromJson(Object? j, {Object? picture}) {
  if (j is! Map<String, dynamic>) return null;
  final DateTime? at = _time(j['startedAt']);
  if (at == null) return null;
  return UnfinishedPost(
    startedAt: at,
    postId: _text(j['postId']),
    videoLost: j['videoLost'] == true,
    picture: picture is String ? base64Decode(picture) : null,
    content: PostContent(
      kind: _kind(j['format']),
      channelIds: (j['channelIds'] as List<dynamic>? ?? const <dynamic>[]).whereType<String>().toList(),
      caption: j['caption'] as String? ?? '',
      mediaUrl: _text(j['mediaUrl']),
      coverUrl: _text(j['coverUrl']),
    ),
  );
}
