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
    this.from = 0,
  });
  final String path;

  /// Where the part that is used begins, and how long it is.
  final double from;
  final double seconds;
  final int width;
  final int height;
  final int bytes;

  /// Only [length] seconds of it, [start] seconds in.
  VideoFile part(double start, double length) =>
      VideoFile(path: path, seconds: length, width: width, height: height, bytes: bytes, from: start);

  /// The longest a video may be: a Story one minute, a Reel a minute and a half.
  static double longest(PostKind kind) => kind == PostKind.story ? 60 : 90;
  static const double shortest = 3;

  static const int maxBytes = 50 * 1024 * 1024;

  bool get isTall => width / height <= 0.6;
  bool get tooShort => seconds < shortest;

  /// Longer than a Reel, so a part has to be chosen. A phone's 90 seconds are
  /// often 90.03.
  bool get tooLong => seconds > 90.5;
}

/// Instagram takes pictures in a post from 4:5 to 1.91:1, and refuses others.
bool fitsInstagram(double shape) => shape > 0.795 && shape < 1.92;

/// The shapes a picture can be cut to: width by height.
enum PictureCut {
  whole(null),
  tall(4 / 5),
  square(1),
  screen(9 / 16);

  const PictureCut(this.shape);
  final double? shape;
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
  instagramShape,
  timePassed,
}

/// The rules of Facebook, Instagram and the server, checked before anything is
/// sent. A draft only has to be something the server can keep. [video] is known
/// and [pictureShape] (its width by its height) are known when they were chosen
/// on this phone.
List<PostProblem> postProblems({
  required PostSend send,
  required PostKind kind,
  required String caption,
  required bool hasPicture,
  required bool hasVideo,
  required bool toFacebook,
  required bool toInstagram,
  VideoFile? video,
  double? pictureShape,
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
      if (kind == PostKind.post && toInstagram && pictureShape != null && !fitsInstagram(pictureShape))
        PostProblem.instagramShape,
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

/// A picture or video on this phone that goes to a WhatsApp Status.
typedef StatusFile = ({String path, String type});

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
