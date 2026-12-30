import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/ago_text.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/text_direction.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';
import '../../domain/entities/post_comment.dart';
import 'post_bits.dart';
import 'post_text.dart';

/// One comment: who, what, on which post, and what became of it.
class CommentTile extends StatelessWidget {
  const CommentTile(this.comment, {required this.channel, this.showPost = true, this.onTap, super.key});
  final PostComment comment;
  final PostChannel? channel;
  final bool showPost;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final PostComment c = comment;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    final TextStyle warn = AppTextStyles.caption.copyWith(color: AppColors.warning.ink(context));
    final String? why = commentWaitReason(l, c);
    return RqCard(
      onTap: onTap,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            // The time goes under a long name instead of cutting it.
            Wrap(spacing: AppSpacing.sm, crossAxisAlignment: WrapCrossAlignment.center, children: <Widget>[
              Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                PageMark(instagram: channel?.instagram ?? false, size: 16),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(isolateText(c.author ?? l.cmtSomeone),
                      style: AppTextStyles.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ]),
              Text(agoText(l, c.at), style: small),
            ]),
            const SizedBox(height: AppSpacing.xs),
            c.body.trim().isEmpty ? Text(l.cmtNoText) : Text(c.body.trim(), textDirection: directionOf(c.body)),
            if (c.status == CommentStatus.replied && c.reply != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              _Reply(c, name: channel?.name),
            ],
            if (c.status == CommentStatus.draft) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(l.cmtDraftReady, style: AppTextStyles.caption.copyWith(color: AppColors.brandBlue.ink(context))),
            ],
            if (why != null) Text(why, style: warn),
            if (c.status == CommentStatus.working) Text(l.cmtWorking, style: small),
            if (c.status == CommentStatus.closed) Text(l.cmtNoAnswerNeeded, style: small),
            if (c.hidden) Text(l.cmtHidden, style: small),
          ]),
        ),
        if (showPost) ...<Widget>[const SizedBox(width: AppSpacing.md), PostPicture(c.postPicture, size: 56)],
      ]),
    );
  }
}

class _Reply extends StatelessWidget {
  const _Reply(this.c, {required this.name});
  final PostComment c;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
      decoration: BoxDecoration(
        border: BorderDirectional(start: BorderSide(color: Theme.of(context).dividerColor, width: 2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(
          <String>[
            if (name != null) isolateText(name!),
            c.byAi ? l.chatByAi : l.cmtByPerson,
            if (c.repliedAt != null) agoText(l, c.repliedAt!),
          ].join(' · '),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Text(c.reply!, textDirection: directionOf(c.reply!)),
      ]),
    );
  }
}
