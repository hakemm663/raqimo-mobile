import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/utils/web_link.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';
import '../../domain/entities/post_comment.dart';
import '../cubit/post_activity_cubits.dart';
import 'comment_tile.dart';
import 'post_text.dart';

/// Opens one comment to answer it, hide it or leave it.
Future<void> openComment(
  BuildContext context, {
  required PostComment comment,
  required PostChannel? channel,
  required CommentsCubit cubit,
  required bool canAnswer,
  String? send,
}) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final String? done = await RqSheet.show<String>(
    context: context,
    title: l.cmtReplyTo(isolateText(comment.author ?? l.cmtSomeone)),
    builder: (_) => ReplySheet(comment: comment, channel: channel, cubit: cubit, canAnswer: canAnswer, send: send),
  );
  if (done != null && context.mounted) AppSnackbar.success(context, done);
}

enum _Work { reply, suggest, hide, close }

/// Pops with what to tell the person once the server has done it.
class ReplySheet extends StatefulWidget {
  const ReplySheet({
    required this.comment,
    required this.channel,
    required this.cubit,
    required this.canAnswer,
    this.send,
    super.key,
  });
  final PostComment comment;
  final PostChannel? channel;
  final CommentsCubit cubit;
  final bool canAnswer;

  /// An answer the person already sent from the notification.
  final String? send;

  @override
  State<ReplySheet> createState() => _ReplySheetState();
}

class _ReplySheetState extends State<ReplySheet> {
  late PostComment _c = widget.comment;
  late final TextEditingController _text = TextEditingController(text: widget.send ?? _c.draft);
  _Work? _busy;
  Failure? _failure;

  @override
  void initState() {
    super.initState();
    if (widget.send == null || !widget.canAnswer || !_c.canAnswer) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _do(_Work.reply);
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _do(_Work work) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    setState(() {
      _busy = work;
      _failure = null;
    });
    final Either<Failure, PostComment> r = await switch (work) {
      _Work.reply => widget.cubit.reply(_c, _text.text),
      _Work.suggest => widget.cubit.suggest(_c),
      _Work.hide => widget.cubit.hide(_c),
      _Work.close => widget.cubit.noAnswer(_c),
    };
    if (!mounted) return;
    r.fold(
      (Failure f) => setState(() {
        _busy = null;
        _failure = f;
      }),
      (PostComment c) {
        final String? done = switch (work) {
          // Only when the server says it is out.
          _Work.reply => c.status == CommentStatus.replied ? l.cmtSent : null,
          _Work.hide => c.hidden ? l.cmtHiddenDone : l.cmtShownDone,
          _Work.close => l.cmtNoAnswerNeeded,
          _Work.suggest => null,
        };
        if (done != null) return Navigator.of(context).pop(done);
        setState(() {
          _busy = null;
          _c = c;
          if (c.draft != null) _text.text = c.draft!;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool idle = _busy == null;
    final bool write = widget.canAnswer && _c.canAnswer;
    final bool empty = _text.text.trim().isEmpty;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      CommentTile(_c, channel: widget.channel),
      if (_c.postCaption != null) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        Text(isolateText(shortCaption(l, _c.postCaption)), style: Theme.of(context).textTheme.bodySmall),
      ],
      const SizedBox(height: AppSpacing.md),
      if (write) ...<Widget>[
        if (_c.draft != null && _c.byAi) ...<Widget>[
          Text(l.cmtAiWrote, style: AppTextStyles.caption.copyWith(color: AppColors.brandBlue.ink(context))),
          const SizedBox(height: AppSpacing.xs),
        ],
        RqField(
          controller: _text,
          label: l.cmtYourAnswer,
          maxLines: 4,
          enabled: idle,
          inputFormatters: maxLength(2200),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.md),
        if (_failure != null) RqInlineError(failureText(l, _failure!)),
        RqButton.primary(
          label: l.cmtPublic,
          loading: _busy == _Work.reply,
          onPressed: idle && !empty ? () => _do(_Work.reply) : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        RqButton.secondary(
          label: empty ? l.cmtWriteForMe : l.cmtWriteAnother,
          icon: Icons.auto_awesome_outlined,
          loading: _busy == _Work.suggest,
          onPressed: idle ? () => _do(_Work.suggest) : null,
        ),
        const SizedBox(height: AppSpacing.sm),
      ] else if (_failure != null)
        RqInlineError(failureText(l, _failure!)),
      Wrap(alignment: WrapAlignment.center, spacing: AppSpacing.sm, children: <Widget>[
        if (widget.canAnswer && _c.waits)
          RqButton.ghost(
            label: l.cmtNoAnswerNeeded,
            loading: _busy == _Work.close,
            onPressed: idle ? () => _do(_Work.close) : null,
          ),
        if (widget.canAnswer)
          RqButton.ghost(
            label: _c.hidden ? l.cmtShow : l.cmtHide,
            loading: _busy == _Work.hide,
            onPressed: idle ? () => _do(_Work.hide) : null,
          ),
        if (_c.postLink != null)
          RqButton.ghost(label: l.cmtOpenPost, onPressed: idle ? () => openWebLink(_c.postLink!) : null),
      ]),
    ]);
  }
}
