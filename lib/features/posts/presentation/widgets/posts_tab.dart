import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';
import '../../domain/entities/social_post.dart';
import '../cubit/posts_cubit.dart';
import 'post_bits.dart';
import 'post_calendar.dart';
import 'post_text.dart';

/// Every post Raqimo knows, the newest first.
class PostsTabView extends StatefulWidget {
  const PostsTabView({
    required this.channels,
    required this.onOpen,
    required this.onHold,
    required this.onNew,
    required this.onPlan,
    super.key,
  });
  final List<PostChannel> channels;
  final void Function(SocialPost post) onOpen;
  final void Function(SocialPost post) onHold;
  final VoidCallback onNew;
  final void Function(DateTime day) onPlan;

  @override
  State<PostsTabView> createState() => _PostsTabViewState();
}

class _PostsTabViewState extends State<PostsTabView> {
  bool _calendar = false;

  Widget _tile(SocialPost p) => _PostTile(
        p,
        key: ValueKey<String>(p.id),
        channels: widget.channels,
        onTap: () => widget.onOpen(p),
        onHold: () => widget.onHold(p),
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return LoadBody<PostsCubit, PostsData>(
      errorTitle: l.pubError,
      slivers: (PostsData d) => <Widget>[
        if (d.posts.isEmpty)
          pageBox(
            RqEmptyState(
              icon: Icons.campaign_outlined,
              title: l.pubNone,
              message: l.pubNoneBody,
              actionLabel: d.canWrite ? l.pubNew : null,
              onAction: d.canWrite ? widget.onNew : null,
            ),
            top: AppSpacing.xl,
          )
        else ...<Widget>[
          pageBox(Wrap(spacing: AppSpacing.sm, children: <Widget>[
            RqChip(label: l.pubList, selected: !_calendar, onTap: () => setState(() => _calendar = false)),
            RqChip(label: l.pubCalendar, selected: _calendar, onTap: () => setState(() => _calendar = true)),
          ])),
          if (_calendar)
            pageBox(PostCalendar(posts: d.posts, tile: _tile, onPlan: d.canPublish ? widget.onPlan : null))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
              sliver: SliverList.separated(
                itemCount: d.posts.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, int i) => _tile(d.posts[i]),
              ),
            ),
        ],
      ],
    );
  }
}

class _PostTile extends StatelessWidget {
  const _PostTile(this.p, {required this.channels, required this.onTap, required this.onHold, super.key});
  final SocialPost p;
  final List<PostChannel> channels;
  final VoidCallback onTap;
  final VoidCallback onHold;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    final (String status, RqStatusTone tone) = postStatusText(l, p.status);
    final String? why = p.results.where((PageResult r) => r.status == PageResultStatus.failed).firstOrNull?.reason;
    return GestureDetector(
      onLongPress: onHold,
      child: RqCard(
        onTap: onTap,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          PostPicture(p.picture, size: 72, kind: p.kind),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(
                isolateText(p.caption == null ? kindText(l, p.kind) : shortCaption(l, p.caption)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(postTimeText(l, p), style: small),
              if (why != null && !(p.status == PostStatus.publishing))
                Text(
                  isolateText(why),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: small?.copyWith(color: AppColors.warning.ink(context)),
                ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  RqStatusBadge(label: status, tone: tone),
                  if (p.kind != PostKind.post) RqStatusBadge(label: kindText(l, p.kind), tone: RqStatusTone.neutral),
                  for (final PostChannel c in channels)
                    if (p.channelIds.contains(c.id)) PageMark(instagram: c.instagram, size: 16),
                  if (p.byAi)
                    Icon(
                      Icons.auto_awesome_outlined,
                      size: 16,
                      color: AppColors.brandBlue.ink(context),
                      semanticLabel: l.pubByAi,
                    ),
                ],
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
