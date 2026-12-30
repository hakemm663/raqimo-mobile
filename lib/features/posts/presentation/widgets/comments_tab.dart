import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';
import '../../domain/entities/post_comment.dart';
import '../cubit/post_activity_cubits.dart';
import 'comment_tile.dart';
import 'post_bits.dart';
import 'post_text.dart';
import 'reply_sheet.dart';

/// Comments of every page: what waits first, and who answers.
class CommentsTab extends StatelessWidget {
  const CommentsTab({required this.data, super.key});
  final ActivityData data;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final CommentsCubit cubit = context.read<CommentsCubit>();
    // The filter changes together with the state.
    final CommentFilter on = context.select((CommentsCubit c) => c.filter);
    final int waiting = context.select((CommentsCubit c) =>
        switch (c.state) { LoadDone<CommentsData>(:final CommentsData data) => data.waiting, _ => 0 });
    final List<PostChannel> channels = data.activity.channels;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
        child: Row(children: <Widget>[
          for (final CommentFilter f in CommentFilter.values)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: RqChip(
                label: f == CommentFilter.waiting && waiting > 0
                    ? '${commentFilterText(l, f)} ${formatNumber(waiting)}'
                    : commentFilterText(l, f),
                selected: on == f,
                onTap: () => cubit.show(f),
              ),
            ),
        ]),
      ),
      Expanded(
        child: LoadBody<CommentsCubit, CommentsData>(
          errorTitle: l.cmtError,
          slivers: (CommentsData d) => <Widget>[
            if (MetaGapNotice.needed(channels, MetaGap.comments))
              pageBox(MetaGapNotice(channels: channels, gap: MetaGap.comments, canConnect: data.canSetMode)),
            ...commentSlivers(context, d, data.activity, cubit),
            pageBox(_Modes(data), top: AppSpacing.xl),
          ],
        ),
      ),
    ]);
  }
}

/// The list of comments, or why there is none.
List<Widget> commentSlivers(
  BuildContext context,
  CommentsData d,
  SocialActivity activity,
  CommentsCubit cubit, {
  bool showPost = true,
}) {
  final AppLocalizations l = AppLocalizations.of(context)!;
  if (d.comments.isEmpty) {
    final bool closed = activity.channels.isNotEmpty && activity.channels.every((PostChannel c) => c.commentsClosed);
    return <Widget>[
      pageBox(RqEmptyState(
        icon: Icons.mode_comment_outlined,
        title: closed
            ? l.cmtClosed
            : cubit.filter == CommentFilter.waiting
                ? l.cmtNoneWaiting
                : l.cmtNone,
        message: closed ? null : l.cmtNoneBody,
      )),
    ];
  }
  return <Widget>[
    for (final PostComment c in d.comments)
      pageBox(CommentTile(
        c,
        key: ValueKey<String>(c.id),
        channel: activity.channel(c.channelId),
        showPost: showPost,
        onTap: () => openComment(context,
            comment: c, channel: activity.channel(c.channelId), cubit: cubit, canAnswer: d.canAnswer),
      )),
    if (d.more)
      pageBox(RqButton.secondary(
        label: l.cmtOlder,
        onPressed: () async {
          final Failure? f = await cubit.older();
          if (f != null && context.mounted) AppSnackbar.error(context, failureText(l, f));
        },
      )),
  ];
}

/// Who answers comments on each page. Only the owner and admins change it.
class _Modes extends StatelessWidget {
  const _Modes(this.data);
  final ActivityData data;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqGroup.form(title: l.cmtWho, children: <Widget>[
      for (final PostChannel c in data.activity.channels)
        _ModeRow(key: ValueKey<String>(c.id), channel: c, canEdit: data.canSetMode),
    ]);
  }
}

class _ModeRow extends StatefulWidget {
  const _ModeRow({required this.channel, required this.canEdit, super.key});
  final PostChannel channel;
  final bool canEdit;

  @override
  State<_ModeRow> createState() => _ModeRowState();
}

class _ModeRowState extends State<_ModeRow> {
  /// What was tapped, until the server has answered.
  CommentMode? _chosen;

  Future<void> _pick(CommentMode mode) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final SocialActivityCubit cubit = context.read<SocialActivityCubit>();
    if (mode == widget.channel.mode || _chosen != null) return;
    if (mode == CommentMode.auto) {
      final bool? yes = await RqDialog.confirm(
        context: context,
        title: l.cmtAutoAsk,
        message: l.cmtAutoAskBody(isolateText(widget.channel.name)),
        confirmLabel: l.cmtAutoYes,
        cancelLabel: l.cancel,
      );
      if (yes != true || !mounted) return;
    }
    setState(() => _chosen = mode);
    final Failure? failure = await cubit.setMode(widget.channel, mode);
    if (!mounted) return;
    setState(() => _chosen = null);
    if (failure != null) AppSnackbar.error(context, failureText(l, failure));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final CommentMode mode = _chosen ?? widget.channel.mode;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Row(children: <Widget>[
        PageMark(instagram: widget.channel.instagram),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(isolateText(widget.channel.name))),
      ]),
      const SizedBox(height: AppSpacing.sm),
      Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs, children: <Widget>[
        for (final CommentMode m in CommentMode.values)
          if (widget.canEdit || m == mode)
            RqChip(
              label: commentModeText(l, m).$1,
              selected: m == mode,
              onTap: widget.canEdit ? () => _pick(m) : null,
            ),
      ]),
      const SizedBox(height: AppSpacing.xs),
      Text(commentModeText(l, mode).$2, style: Theme.of(context).textTheme.bodySmall),
    ]);
  }
}
