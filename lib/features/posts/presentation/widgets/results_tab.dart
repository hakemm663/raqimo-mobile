import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/ago_text.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';
import '../cubit/post_activity_cubits.dart';
import 'post_bits.dart';
import 'post_text.dart';

/// Followers, what people did with the posts, and every post of the period.
class ResultsTab extends StatefulWidget {
  const ResultsTab({required this.data, super.key});
  final ActivityData data;

  @override
  State<ResultsTab> createState() => _ResultsTabState();
}

class _ResultsTabState extends State<ResultsTab> {
  static const List<int> _periods = <int>[7, 30, 90];
  bool _best = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final SocialActivityCubit cubit = context.read<SocialActivityCubit>();
    final SocialActivity a = widget.data.activity;
    final List<PostLesson> lessons = lessonsOf(a.posts);
    final bool unknown = <int?>[a.totals.views, a.totals.reach, a.totals.shares, a.totals.saves].contains(null);
    return RqRefresh(
      onRefresh: cubit.refresh,
      child: CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: <Widget>[
        pageBox(Wrap(spacing: AppSpacing.sm, children: <Widget>[
          for (final int days in _periods)
            RqChip(
              label: l.resDays(formatNumber(days)),
              selected: a.days == days,
              onTap: () => cubit.show(days),
            ),
        ])),
        if (MetaGapNotice.needed(a.channels, MetaGap.numbers))
          pageBox(MetaGapNotice(channels: a.channels, gap: MetaGap.numbers, canConnect: widget.data.canSetMode)),
        pageBox(
          RqGroup(title: l.resPages, children: <Widget>[
            for (final PostChannel c in a.channels) _PageRow(c),
          ]),
          top: AppSpacing.lg,
        ),
        if (a.posts.isEmpty)
          pageBox(
            RqEmptyState(
              icon: Icons.image_outlined,
              title: localDigits(l.resNothing(formatNumber(a.days))),
              message: a.days < 90 ? l.resNothingBody : null,
            ),
            top: AppSpacing.xl,
          )
        else ...<Widget>[
          pageBox(
            _Numbers(<(String, int?)>[
              (l.resViews, a.totals.views),
              (l.resReach, a.totals.reach),
              (l.resLikes, a.totals.likes),
              (l.resComments, a.totals.comments),
              (l.resShares, a.totals.shares),
              (l.resSaves, a.totals.saves),
            ]),
            top: AppSpacing.lg,
          ),
          if (unknown) pageBox(Text(l.resUnknown, style: Theme.of(context).textTheme.bodySmall), top: AppSpacing.sm),
          if (lessons.isNotEmpty)
            pageBox(
              RqGroup.form(title: l.resLearn, children: <Widget>[
                for (final PostLesson x in lessons)
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                    Icon(Icons.lightbulb_outline_rounded, size: 20, color: AppColors.brandBlue.ink(context)),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(localDigits(lessonText(l, x)))),
                  ]),
              ]),
              top: AppSpacing.xl,
            ),
          pageBox(
            Wrap(
              spacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(l.resPosts, style: AppTextStyles.title),
                const SizedBox(width: AppSpacing.sm),
                RqChip(label: l.resNewest, selected: !_best, onTap: () => setState(() => _best = false)),
                RqChip(label: l.resBest, selected: _best, onTap: () => setState(() => _best = true)),
              ],
            ),
            top: AppSpacing.xl,
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                mainAxisExtent: _cellHeight(context),
              ),
              itemCount: a.posts.length,
              itemBuilder: (_, int i) {
                final PostStats p = (_best ? a.bestFirst : a.posts)[i];
                return _PostCell(p, channel: a.channel(p.channelId), activity: a);
              },
            ),
          ),
        ],
        SliverPadding(padding: EdgeInsets.only(bottom: pageBottomPadding(context))),
      ]),
    );
  }

  /// The square picture and three lines of text under it, at any text size.
  static double _cellHeight(BuildContext context) {
    final double wide = MediaQuery.sizeOf(context).width - AppSpacing.lg * 2;
    final int columns = (wide / (240 + AppSpacing.md)).ceil();
    final double cell = (wide - AppSpacing.md * (columns - 1)) / columns;
    return cell + MediaQuery.textScalerOf(context).scale(72) + AppSpacing.lg * 2;
  }
}

class _PageRow extends StatelessWidget {
  const _PageRow(this.c);
  final PostChannel c;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final int gained = c.followersGained ?? 0;
    return RqListRow(
      leading: SizedBox.square(dimension: 40, child: Center(child: PageMark(instagram: c.instagram, size: 28))),
      title: isolateText(c.name),
      subtitle: l.resFollowers(postNumber(c.followers)),
      trailing: gained == 0
          ? null
          : Text(
              isolateText('${gained > 0 ? '+' : '−'}${postNumber(gained.abs())}'),
              textDirection: TextDirection.ltr,
              style: AppTextStyles.bodyStrong
                  .copyWith(color: (gained > 0 ? AppColors.positive : AppColors.warning).ink(context)),
            ),
    );
  }
}

/// Small figures, two or three beside each other.
class _Numbers extends StatelessWidget {
  const _Numbers(this.values);
  final List<(String, int?)> values;

  @override
  Widget build(BuildContext context) => RqCard(
        child: LayoutBuilder(builder: (BuildContext context, BoxConstraints box) {
          final int columns = MediaQuery.textScalerOf(context).scale(1) > 1.25 ? 2 : 3;
          return Wrap(runSpacing: AppSpacing.lg, children: <Widget>[
            for (final (String label, int? value) in values)
              SizedBox(
                width: box.maxWidth / columns,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                  Text(postNumber(value), style: AppTextStyles.title),
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                ]),
              ),
          ]);
        }),
      );
}

class _PostCell extends StatelessWidget {
  const _PostCell(this.p, {required this.channel, required this.activity});
  final PostStats p;
  final PostChannel? channel;
  final SocialActivity activity;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    Widget count(IconData icon, String label, int? n) => Semantics(
          label: '$label ${postNumber(n)}',
          excludeSemantics: true,
          child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
            Icon(icon, size: 14, color: small?.color),
            const SizedBox(width: 3),
            Text(postNumber(n), style: AppTextStyles.caption),
          ]),
        );
    return RqCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push('/posts/results', extra: (post: p, activity: activity)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Stack(children: <Widget>[
          PostPicture(p.pictureUrl, size: null, kind: p.kind, radius: AppRadius.card),
          PositionedDirectional(
            top: AppSpacing.sm,
            start: AppSpacing.sm,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: PageMark(instagram: channel?.instagram ?? false, size: 16),
            ),
          ),
          if (p.kind != PostKind.post)
            const PositionedDirectional(
              top: AppSpacing.sm,
              end: AppSpacing.sm,
              child: Icon(Icons.movie_outlined, color: Colors.white, shadows: <Shadow>[Shadow(blurRadius: 6)]),
            ),
        ]),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(isolateText(shortCaption(l, p.caption)), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(agoText(l, p.postedAt), style: small, maxLines: 1, overflow: TextOverflow.ellipsis),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(children: <Widget>[
                  count(Icons.visibility_outlined, l.resViews, p.views),
                  const SizedBox(width: AppSpacing.sm),
                  count(Icons.favorite_border_rounded, l.resLikes, p.likes),
                  const SizedBox(width: AppSpacing.sm),
                  count(Icons.mode_comment_outlined, l.resComments, p.comments),
                ]),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
