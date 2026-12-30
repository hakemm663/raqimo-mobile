/// Who answers comments on a page: only people, Raqimo writes and a person
/// sends, or Raqimo alone.
enum CommentMode { off, suggest, auto }

enum PostKind { post, reel, story }

/// What Meta did not allow yet.
enum MetaGap { posts, comments, numbers }

/// A Facebook page or an Instagram account. A number that is null is unknown,
/// never 0.
class PostChannel {
  const PostChannel({
    required this.id,
    required this.instagram,
    required this.name,
    required this.mode,
    this.followers,
    this.followersGained,
    this.missing = const <String>{},
    this.problem,
  });

  final String id;
  final bool instagram;
  final String name;
  final CommentMode mode;
  final int? followers;
  final int? followersGained;

  /// The permissions Meta still withholds, by their Meta names.
  final Set<String> missing;
  final String? problem;

  static const Set<String> _comments = <String>{
    'pages_read_user_content',
    'pages_manage_engagement',
    'instagram_manage_comments',
  };
  static const Set<String> _numbers = <String>{'read_insights', 'instagram_manage_insights'};

  /// Its comments can not even be read.
  bool get commentsClosed =>
      missing.contains('pages_read_user_content') || missing.contains('instagram_manage_comments');

  Set<String> missingFor(MetaGap gap) => switch (gap) {
        MetaGap.comments => missing.intersection(_comments),
        MetaGap.numbers => missing.intersection(_numbers),
        MetaGap.posts => missing.difference(_comments).difference(_numbers),
      };

  bool lacks(MetaGap gap) => missingFor(gap).isNotEmpty || problem != null;
}

class PostStats {
  const PostStats({
    required this.id,
    required this.channelId,
    required this.externalId,
    required this.kind,
    required this.postedAt,
    required this.likes,
    required this.comments,
    this.caption,
    this.permalink,
    this.pictureUrl,
    this.shares,
    this.saves,
    this.views,
    this.reach,
    this.clicks,
    this.follows,
  });

  final String id;
  final String channelId;

  /// Meta's own id of the post; comments name it.
  final String externalId;
  final PostKind kind;
  final DateTime postedAt;
  final int likes;
  final int comments;
  final String? caption;
  final String? permalink;
  final String? pictureUrl;
  final int? shares;
  final int? saves;
  final int? views;
  final int? reach;
  final int? clicks;
  final int? follows;

  /// Everything people did with it.
  int get reactions => likes + comments + (shares ?? 0) + (saves ?? 0);
}

typedef PostTotals = ({int? views, int? reach, int? likes, int? comments, int? shares, int? saves});

class SocialActivity {
  const SocialActivity({required this.days, required this.channels, required this.totals, required this.posts});
  final int days;
  final List<PostChannel> channels;
  final PostTotals totals;
  final List<PostStats> posts;

  PostChannel? channel(String id) => channels.where((PostChannel c) => c.id == id).firstOrNull;

  /// The best first: what people did most with.
  List<PostStats> get bestFirst =>
      <PostStats>[...posts]..sort((PostStats a, PostStats b) => b.reactions.compareTo(a.reactions));
}

/// What the numbers say. Only when there is enough to say it honestly.
sealed class PostLesson {
  const PostLesson();
}

class StandoutPost extends PostLesson {
  const StandoutPost(this.post, this.times);
  final PostStats post;

  /// How many times the average.
  final double times;
}

class ReelsOrPictures extends PostLesson {
  const ReelsOrPictures({required this.reelsWin});
  final bool reelsWin;
}

class ReactionRate extends PostLesson {
  const ReactionRate(this.per100Views);
  final double per100Views;
}

List<PostLesson> lessonsOf(List<PostStats> posts) {
  if (posts.length < 3) return const <PostLesson>[];
  int sum(Iterable<PostStats> l) => l.fold(0, (int n, PostStats p) => n + p.reactions);
  double average(List<PostStats> l) => sum(l) / l.length;

  final List<PostLesson> out = <PostLesson>[];
  final double all = average(posts);
  final PostStats best = posts.reduce((PostStats a, PostStats b) => b.reactions > a.reactions ? b : a);
  if (all > 0 && best.reactions >= all * 1.5) out.add(StandoutPost(best, best.reactions / all));

  final List<PostStats> reels = posts.where((PostStats p) => p.kind == PostKind.reel).toList();
  final List<PostStats> pictures = posts.where((PostStats p) => p.kind == PostKind.post).toList();
  if (reels.length >= 2 && pictures.length >= 2) {
    final double r = average(reels), q = average(pictures);
    if (r > q * 1.3) {
      out.add(const ReelsOrPictures(reelsWin: true));
    } else if (q > r * 1.3) {
      out.add(const ReelsOrPictures(reelsWin: false));
    }
  }

  final List<PostStats> seen = posts.where((PostStats p) => (p.views ?? 0) > 0).toList();
  if (seen.length >= 3) {
    out.add(ReactionRate(sum(seen) / seen.fold<int>(0, (int n, PostStats p) => n + p.views!) * 100));
  }
  return out;
}
