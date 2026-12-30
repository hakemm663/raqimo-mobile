import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:share_plus/share_plus.dart';

import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/share_origin.dart';
import '../../../../core/utils/text_direction.dart';
import '../../../../core/utils/web_link.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';
import '../../domain/entities/social_post.dart';
import '../cubit/posts_cubit.dart';
import 'post_bits.dart';
import 'post_text.dart';

/// One post: what became of it on each page, and what can still be done.
/// [onEdit] opens the composer.
Future<void> openPost(
  BuildContext context, {
  required SocialPost post,
  required List<PostChannel> channels,
  required PostsCubit cubit,
  required PostsData data,
  required void Function(SocialPost post) onEdit,
}) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final Object? done = await RqSheet.show<Object>(
    context: context,
    title: kindText(l, post.kind),
    builder: (_) => _PostSheet(
      post: post,
      channels: channels,
      cubit: cubit,
      canWrite: data.canWrite && post.isOpen,
      canPublish: data.canPublish && post.isOpen,
    ),
  );
  if (!context.mounted) return;
  switch (done) {
    case _Edit():
      onEdit(post);
    case final SocialPost p:
      tellOutcome(context, p);
    case final String text:
      AppSnackbar.success(context, text);
  }
}

Future<bool> askDeletePost(BuildContext context) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  return await RqDialog.confirm(
        context: context,
        title: l.pubDeleteAsk,
        message: l.pubDeleteBody,
        confirmLabel: l.delete,
        cancelLabel: l.cancel,
        destructive: true,
      ) ??
      false;
}

enum PostChoice { edit, plan, copy, delete }

/// What can be done with a post that was held down; null when nothing was chosen.
Future<PostChoice?> askPostChoice(BuildContext context, SocialPost post, PostsData data) {
  final AppLocalizations l = AppLocalizations.of(context)!;
  return RqSheet.show<PostChoice>(
    context: context,
    title: l.pubOptions,
    contentPadding: RqSheet.listPadding,
    builder: (BuildContext sheet) => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      for (final (PostChoice c, IconData icon, String text, Color color, bool may)
          in <(PostChoice, IconData, String, Color, bool)>[
        (PostChoice.edit, Icons.edit_outlined, l.pubEdit, AppColors.brandBlue, post.isOpen),
        (PostChoice.plan, Icons.schedule_rounded, l.pubSchedule, AppColors.brandTeal, post.isOpen && data.canPublish),
        (PostChoice.copy, Icons.copy_rounded, l.pubCopy, AppColors.brandBlue, true),
        (PostChoice.delete, Icons.delete_outline_rounded, l.delete, AppColors.negative, post.isOpen),
      ])
        if (may)
          RqListRow(
            leading: RqIconTile(icon: icon, color: color),
            title: text,
            showChevron: false,
            onTap: () => Navigator.of(sheet).pop(c),
          ),
    ]),
  );
}

void tellOutcome(BuildContext context, SocialPost p) {
  final (String text, bool good) = postOutcomeText(AppLocalizations.of(context)!, p);
  good ? AppSnackbar.success(context, text) : AppSnackbar.error(context, text);
}

class _Edit {
  const _Edit();
}

class _PostSheet extends StatefulWidget {
  const _PostSheet({
    required this.post,
    required this.channels,
    required this.cubit,
    required this.canWrite,
    required this.canPublish,
  });
  final SocialPost post;
  final List<PostChannel> channels;
  final PostsCubit cubit;
  final bool canWrite;
  final bool canPublish;

  @override
  State<_PostSheet> createState() => _PostSheetState();
}

enum _Work { publish, status, remove }

class _PostSheetState extends State<_PostSheet> {
  _Work? _busy;
  Failure? _failure;

  PostChannel? _channel(String id) => widget.channels.where((PostChannel c) => c.id == id).firstOrNull;

  Future<void> _publish() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String pages = widget.post.channelIds
        .map(_channel)
        .nonNulls
        .map((PostChannel c) => isolateText(c.name))
        .join(l.localeName == 'ar' ? '، ' : ', ');
    final bool? yes = await RqDialog.confirm(
      context: context,
      title: l.pubNowAsk,
      message: l.pubNowAskBody(pages),
      confirmLabel: l.pubPublish,
      cancelLabel: l.cancel,
    );
    if (yes != true || !mounted) return;
    _start(_Work.publish);
    final Either<Failure, SocialPost> r = await widget.cubit.publish(widget.post);
    if (mounted) r.fold(_fail, (SocialPost p) => Navigator.of(context).pop(p));
  }

  /// WhatsApp lets only a person post a Status, so nobody says "published" here.
  Future<void> _toStatus() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Rect from = shareOrigin(context);
    _start(_Work.status);
    final Either<Failure, StatusFile?> r = await widget.cubit.statusFile(widget.post);
    if (!mounted) return;
    if (r.getLeft().toNullable() case final Failure f) return _fail(f);
    final StatusFile? file = r.toNullable();
    final String? text = widget.post.caption;
    // WhatsApp drops the text that comes with a file on some phones.
    if (text != null) await Clipboard.setData(ClipboardData(text: text));
    bool opened = await widget.cubit.openWhatsApp(file, text);
    if (!opened) {
      try {
        final ShareResult s = await SharePlus.instance.share(ShareParams(
          files: file == null ? null : <XFile>[XFile(file.path, mimeType: file.type)],
          text: file == null ? text : null,
          sharePositionOrigin: from,
        ));
        opened = s.status == ShareResultStatus.success && s.raw.toLowerCase().contains('whatsapp');
      } catch (_) {
        if (mounted) _fail(const UnknownFailure());
        return;
      }
    }
    if (!mounted) return;
    opened ? Navigator.of(context).pop(l.stsOpened) : setState(() => _busy = null);
  }

  Future<void> _remove() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (!await askDeletePost(context) || !mounted) return;
    _start(_Work.remove);
    final Failure? f = await widget.cubit.remove(widget.post);
    if (mounted) f == null ? Navigator.of(context).pop(l.pubDeleted) : _fail(f);
  }

  void _start(_Work work) => setState(() {
        _busy = work;
        _failure = null;
      });

  void _fail(Failure f) => setState(() {
        _busy = null;
        _failure = f;
      });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final SocialPost p = widget.post;
    final bool idle = _busy == null;
    final (String status, RqStatusTone tone) = postStatusText(l, p.status);
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    // A page it can go to must still be connected.
    final bool hasPage = p.channelIds.any((String id) => _channel(id) != null);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        PostPicture(p.picture, size: 88, kind: p.kind),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            RqStatusBadge(label: status, tone: tone),
            const SizedBox(height: AppSpacing.sm),
            Text(postTimeText(l, p), style: small),
            if (p.byAi) Text(l.pubByAi, style: small),
          ]),
        ),
      ]),
      if (p.caption != null) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        Text(p.caption!, textDirection: directionOf(p.caption!))
      ],
      if (p.linkUrl != null) ...<Widget>[
        const SizedBox(height: AppSpacing.xs),
        Text(l.pubLinkToo(isolateText(p.linkUrl!)), style: small),
      ],
      if (p.status == PostStatus.publishing) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        Text(l.pubPreparing, style: small),
      ],
      const SizedBox(height: AppSpacing.md),
      for (final String id in p.channelIds) _PageLine(channel: _channel(id), result: p.resultOn(id)),
      if (_failure != null) RqInlineError(failureText(l, _failure!)),
      if (widget.canPublish && hasPage) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        RqButton.primary(
          label: p.status == PostStatus.failed ? l.pubTryAgain : l.pubNow,
          loading: _busy == _Work.publish,
          onPressed: idle ? _publish : null,
        ),
      ],
      if (p.mediaUrl != null || p.caption != null) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        RqButton.secondary(
          label: l.stsShare,
          svg: 'assets/icons/whatsapp.svg',
          loading: _busy == _Work.status,
          onPressed: idle ? _toStatus : null,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(p.caption == null ? l.stsHintNoText : l.stsHint, style: small),
      ],
      if (widget.canWrite) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        RqButton.secondary(
          label: l.pubEdit,
          onPressed: idle ? () => Navigator.of(context).pop(const _Edit()) : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        RqButton.ghost(label: l.delete, loading: _busy == _Work.remove, onPressed: idle ? _remove : null),
      ],
    ]);
  }
}

class _PageLine extends StatelessWidget {
  const _PageLine({required this.channel, required this.result});
  final PostChannel? channel;
  final PageResult? result;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final PageResult? r = result;
    final bool failed = r?.status == PageResultStatus.failed;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(children: <Widget>[
        if (channel != null) PageMark(instagram: channel!.instagram) else const Icon(Icons.link_off_rounded, size: 20),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(channel == null ? l.pubPageGone : isolateText(channel!.name)),
            if (r != null)
              Text(
                switch (r.status) {
                  PageResultStatus.published => l.pubOnPage,
                  PageResultStatus.processing => l.pubPagePreparing,
                  PageResultStatus.failed => r.reason == null ? l.pubPageFailed : isolateText(r.reason!),
                },
                style: failed ? small?.copyWith(color: AppColors.warning.ink(context)) : small,
              ),
          ]),
        ),
        if (r?.link != null) RqButton.ghost(label: l.pubOpen, onPressed: () => openWebLink(r!.link!)),
      ]),
    );
  }
}
