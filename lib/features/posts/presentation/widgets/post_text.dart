import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';
import '../../domain/entities/post_comment.dart';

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
