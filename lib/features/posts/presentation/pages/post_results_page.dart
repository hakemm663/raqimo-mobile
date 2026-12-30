import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/ago_text.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/text_direction.dart';
import '../../../../core/utils/web_link.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';
import '../cubit/post_activity_cubits.dart';
import '../widgets/comments_tab.dart';
import '../widgets/post_bits.dart';
import '../widgets/post_text.dart';

/// A post out of the results that were just shown.
typedef ShownPost = ({PostStats post, SocialActivity activity});

/// The numbers of one post and its comments.
class PostResultsPage extends StatelessWidget {
  const PostResultsPage(this.shown, {super.key});
  final ShownPost shown;

  @override
  Widget build(BuildContext context) => BlocProvider<CommentsCubit>(
        create: (_) => getIt<CommentsCubit>(param1: shown.post)..load(),
        child: PostResultsView(shown),
      );
}

@visibleForTesting
class PostResultsView extends StatelessWidget {
  const PostResultsView(this.shown, {super.key});
  final ShownPost shown;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final PostStats p = shown.post;
    final PostChannel? channel = shown.activity.channel(p.channelId);
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    final List<(IconData, String, int?)> rows = <(IconData, String, int?)>[
      (Icons.visibility_outlined, l.resViews, p.views),
      (Icons.sensors_rounded, l.resReach, p.reach),
      (Icons.favorite_border_rounded, l.resLikes, p.likes),
      (Icons.mode_comment_outlined, l.resComments, p.comments),
      (Icons.send_outlined, l.resShares, p.shares),
      if (channel?.instagram ?? false) ...<(IconData, String, int?)>[
        (Icons.bookmark_border_rounded, l.resSaves, p.saves),
        (Icons.person_add_alt_outlined, l.resFollows, p.follows),
      ] else
        (Icons.ads_click_rounded, l.resClicks, p.clicks),
    ];
    return Scaffold(
      appBar: RqAppBar(
        title: switch (p.kind) {
          PostKind.post => l.resPost,
          PostKind.reel => l.resReel,
          PostKind.story => l.resStory,
        },
      ),
      body: LoadBody<CommentsCubit, CommentsData>(
        errorTitle: l.cmtError,
        slivers: (CommentsData d) => <Widget>[
          pageBox(Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: PostPicture(p.pictureUrl, size: null, kind: p.kind, radius: AppRadius.card),
            ),
          )),
          pageBox(Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Row(children: <Widget>[
              PageMark(instagram: channel?.instagram ?? false, size: 16),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  <String>[if (channel != null) isolateText(channel.name), agoText(l, p.postedAt)].join(' · '),
                  style: small,
                ),
              ),
            ]),
            if (p.caption != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(p.caption!, textDirection: directionOf(p.caption!), maxLines: 6, overflow: TextOverflow.ellipsis),
            ],
          ])),
          pageBox(RqCard(
            child: Column(children: <Widget>[
              for (final (IconData icon, String label, int? value) in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: MergeSemantics(
                    child: Row(children: <Widget>[
                      Icon(icon, size: 20, color: small?.color),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: Text(label)),
                      Text(postNumber(value), style: Theme.of(context).textTheme.titleMedium),
                    ]),
                  ),
                ),
            ]),
          )),
          if (rows.any(((IconData, String, int?) r) => r.$3 == null))
            pageBox(Text(l.resUnknown, style: small), top: AppSpacing.sm),
          if (p.permalink != null)
            pageBox(RqButton.secondary(label: l.cmtOpenPost, onPressed: () => openWebLink(p.permalink!))),
          pageBox(Text(l.resComments, style: Theme.of(context).textTheme.titleMedium), top: AppSpacing.xl),
          ...commentSlivers(context, d, shown.activity, context.read<CommentsCubit>(), showPost: false),
        ],
      ),
    );
  }
}
