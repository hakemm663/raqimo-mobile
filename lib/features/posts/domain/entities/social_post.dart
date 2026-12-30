import 'post_activity.dart';

enum PostStatus { draft, scheduled, publishing, published, partlyFailed, failed }

enum PageResultStatus { processing, published, failed }

/// What became of a post on one page.
class PageResult {
  const PageResult({required this.channelId, required this.status, this.link, this.reason});
  final String channelId;
  final PageResultStatus status;
  final String? link;

  /// Why it is not there, in the words of the server.
  final String? reason;
}

bool isVideoLink(String? url) =>
    url != null && RegExp(r'\.(mp4|mov)$', caseSensitive: false).hasMatch(url.split(RegExp('[?#]')).first);

/// A post Raqimo wrote, planned or published.
class SocialPost {
  const SocialPost({
    required this.id,
    required this.kind,
    required this.status,
    required this.createdAt,
    this.caption,
    this.mediaUrl,
    this.coverUrl,
    this.linkUrl,
    this.channelIds = const <String>[],
    this.scheduledAt,
    this.publishedAt,
    this.results = const <PageResult>[],
    this.byAi = false,
    this.suggestedDay,
  });

  final String id;
  final PostKind kind;
  final PostStatus status;
  final DateTime createdAt;
  final String? caption;
  final String? mediaUrl;
  final String? coverUrl;
  final String? linkUrl;
  final List<String> channelIds;
  final DateTime? scheduledAt;
  final DateTime? publishedAt;
  final List<PageResult> results;
  final bool byAi;

  /// The day Raqimo proposes for its draft. Nothing is planned by it.
  final DateTime? suggestedDay;

  bool get isVideo => isVideoLink(mediaUrl);

  /// What can be shown of it as a picture.
  String? get picture => isVideo ? coverUrl : mediaUrl;

  /// When it went out, or will.
  DateTime? get shownAt => status == PostStatus.scheduled ? scheduledAt : publishedAt;

  /// Not on any page yet, so it can still be changed, sent or deleted.
  bool get isOpen => status == PostStatus.draft || status == PostStatus.scheduled || status == PostStatus.failed;

  PageResult? resultOn(String channelId) => results.where((PageResult r) => r.channelId == channelId).firstOrNull;
}

/// What a person made in the composer.
class PostContent {
  const PostContent({required this.kind, required this.channelIds, this.caption = '', this.mediaUrl, this.coverUrl});
  final PostKind kind;
  final List<String> channelIds;
  final String caption;
  final String? mediaUrl;
  final String? coverUrl;
}

enum PostSend { draft, schedule, publish }

/// A video on this phone, its size as a person sees it.
class VideoFile {
  const VideoFile({
    required this.path,
    required this.seconds,
    required this.width,
    required this.height,
    required this.bytes,
  });
  final String path;
  final double seconds;
  final int width;
  final int height;
  final int bytes;

  static const int maxBytes = 50 * 1024 * 1024;

  bool get isTall => width / height <= 0.6;
  bool get tooShort => seconds < 3;

  /// Longer than a Reel, so of no use here. A phone's 90 seconds are often 90.03.
  bool get tooLong => seconds > 90.5;
}

/// Why a post can not go out as it is.
enum PostProblem {
  noPage,
  empty,
  reelNeedsVideo,
  storyNeedsMedia,
  videoInPost,
  instagramNeedsPicture,
  storyTooLong,
  facebookNeedsTall,
  timePassed,
}

/// The rules of Facebook, Instagram and the server, checked before anything is
/// sent. A draft only has to be something the server can keep. [video] is known
/// when it was chosen on this phone.
List<PostProblem> postProblems({
  required PostSend send,
  required PostKind kind,
  required String caption,
  required bool hasPicture,
  required bool hasVideo,
  required bool toFacebook,
  required bool toInstagram,
  VideoFile? video,
  DateTime? at,
  required DateTime now,
}) {
  final bool media = hasPicture || hasVideo;
  return <PostProblem>[
    if (kind == PostKind.post && hasVideo) PostProblem.videoInPost,
    if (send != PostSend.draft) ...<PostProblem>[
      if (!toFacebook && !toInstagram) PostProblem.noPage,
      if (kind == PostKind.post && !media && caption.trim().isEmpty) PostProblem.empty,
      if (kind == PostKind.post && !media && caption.trim().isNotEmpty && toInstagram)
        PostProblem.instagramNeedsPicture,
      if (kind == PostKind.reel && !hasVideo) PostProblem.reelNeedsVideo,
      if (kind == PostKind.story && !media) PostProblem.storyNeedsMedia,
      if (kind == PostKind.story && video != null && video.seconds > 60.5) PostProblem.storyTooLong,
      if (kind != PostKind.post && toFacebook && video != null && (!video.isTall || video.width < 540))
        PostProblem.facebookNeedsTall,
      if (send == PostSend.schedule && (at == null || at.isBefore(now.add(const Duration(minutes: 1)))))
        PostProblem.timePassed,
    ],
  ];
}

/// A post that was being made: kept on the phone while the person writes.
class UnfinishedPost {
  const UnfinishedPost({
    required this.content,
    required this.startedAt,
    this.postId,
    this.picture,
    this.videoLost = false,
  });
  final PostContent content;
  final DateTime startedAt;
  final String? postId;

  /// A picture that is not on the server yet.
  final List<int>? picture;

  /// A video was chosen, but its upload had not begun.
  final bool videoLost;
}
