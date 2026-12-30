import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';
import '../../domain/entities/post_comment.dart';
import '../../domain/entities/social_post.dart';
import '../cubit/composer_cubit.dart';

/// Null is a number Meta did not share: a dash, never 0.
String postNumber(int? n) => n == null ? '—' : (n >= 10000 ? formatCompact(n) : formatNumber(n));

(String, String) commentModeText(AppLocalizations l, CommentMode m) => switch (m) {
      CommentMode.off => (l.cmtOff, l.cmtOffBody),
      CommentMode.suggest => (l.cmtSuggest, l.cmtSuggestBody),
      CommentMode.auto => (l.cmtAuto, l.cmtAutoBody),
    };

String commentFilterText(AppLocalizations l, CommentFilter f) => switch (f) {
      CommentFilter.waiting => l.cmtWaiting,
      CommentFilter.answered => l.cmtAnswered,
      CommentFilter.all => l.cmtAll,
    };

/// Why an answer waits, in words the owner knows. The AI writes sentences
/// itself; everything else is a code.
String? commentWaitReason(AppLocalizations l, PostComment c) => !c.waits
    ? null
    : switch (c.note) {
        null => null,
        'unknown_number' => l.cmtWhyNumber,
        'unknown_link' => l.cmtWhyLink,
        'address' => l.cmtWhyAddress,
        'too_long' => l.cmtWhyLong,
        'unsure' => l.cmtWhyUnsure,
        'permission_missing' => l.cmtWhyPermission,
        'app_review_required' => l.cmtWhyReview,
        'token_expired' => l.cmtWhyToken,
        final String note => RegExp(r'^[a-z_]+$').hasMatch(note) ? l.cmtWhyRefused : note,
      };

String lessonText(AppLocalizations l, PostLesson lesson) => switch (lesson) {
      StandoutPost(:final PostStats post, :final double times) =>
        l.resLessonBest(isolateText(shortCaption(l, post.caption)), formatNumber((times * 10).round() / 10)),
      ReelsOrPictures(:final bool reelsWin) => reelsWin ? l.resLessonReels : l.resLessonPictures,
      ReactionRate(:final double per100Views) => l.resLessonRate(formatNumber((per100Views * 10).round() / 10)),
    };

/// One line of a caption.
String shortCaption(AppLocalizations l, String? caption) {
  final String line = (caption ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
  if (line.isEmpty) return l.resNoText;
  return line.runes.length <= 40 ? line : '${String.fromCharCodes(line.runes.take(40))}…';
}

String kindText(AppLocalizations l, PostKind k) => switch (k) {
      PostKind.post => l.pubKindPost,
      PostKind.reel => l.pubKindReel,
      PostKind.story => l.pubKindStory,
    };

(String, RqStatusTone) postStatusText(AppLocalizations l, PostStatus s) => switch (s) {
      PostStatus.draft => (l.pubStDraft, RqStatusTone.neutral),
      PostStatus.scheduled => (l.pubStScheduled, RqStatusTone.info),
      PostStatus.publishing => (l.pubStPublishing, RqStatusTone.info),
      PostStatus.published => (l.pubStPublished, RqStatusTone.positive),
      PostStatus.partlyFailed => (l.pubStPartly, RqStatusTone.warning),
      PostStatus.failed => (l.pubStFailed, RqStatusTone.warning),
    };

String postProblemText(AppLocalizations l, PostProblem p) => switch (p) {
      PostProblem.noPage => l.pubNoPage,
      PostProblem.empty => l.pubEmpty,
      PostProblem.reelNeedsVideo => l.pubReelNeedsVideo,
      PostProblem.storyNeedsMedia => l.pubStoryNeedsMedia,
      PostProblem.videoInPost => l.pubVideoInPost,
      PostProblem.instagramNeedsPicture => l.pubInstagramPicture,
      PostProblem.storyTooLong => l.pubStoryTooLong,
      PostProblem.facebookNeedsTall => l.pubFacebookTall,
      PostProblem.instagramShape => l.pubInstagramShape,
      PostProblem.timePassed => l.pubTimePassed,
    };

String videoRefusalText(AppLocalizations l, VideoRefusal r) => switch (r) {
      VideoRefusal.tooShort => l.pubTooShort,
      VideoRefusal.tooLong => l.pubTooLong,
      VideoRefusal.tooBig => l.pubTooBig,
      VideoRefusal.unreadable => l.pubUnreadable,
    };

String videoStuckText(AppLocalizations l, Failure f) => switch (f) {
      NetworkFailure() => l.pubStuckOffline,
      ValidationFailure(field: 'unreadable') => l.pubStuckUnreadable,
      ServerFailure(:final String? userMessage) when userMessage != null => failureText(l, f),
      _ => l.pubStuck,
    };

/// What to say once the server has answered. Never "published" before it is.
(String, bool good) postOutcomeText(AppLocalizations l, SocialPost p) => switch (p.status) {
      PostStatus.published => (l.pubIsOut, true),
      PostStatus.publishing => (l.pubIsPreparing, true),
      PostStatus.scheduled => (l.pubIsPlanned(formatDateTime(p.scheduledAt ?? DateTime.now())), true),
      PostStatus.draft => (l.pubIsSaved, true),
      PostStatus.partlyFailed || PostStatus.failed => (l.pubIsNotOut, false),
    };

/// When it went out, goes out, or was written.
String postTimeText(AppLocalizations l, SocialPost p) => switch (p.status) {
      PostStatus.scheduled when p.scheduledAt != null => l.pubGoesOut(formatDateTime(p.scheduledAt!)),
      PostStatus.draft when p.suggestedDay != null => l.pubSuggested(formatDayMonth(p.suggestedDay!)),
      _ => formatDateTime(p.publishedAt ?? p.createdAt),
    };
