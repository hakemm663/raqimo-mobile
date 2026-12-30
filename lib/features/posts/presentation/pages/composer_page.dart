import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/share/shared_inbox.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/widgets/time_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';
import '../../domain/entities/social_post.dart';
import '../cubit/composer_cubit.dart';
import '../post_media_picker.dart';
import '../widgets/composer_media_box.dart';
import '../widgets/post_bits.dart';
import '../widgets/post_text.dart';
import 'cut_picture_page.dart';
import 'post_preview_page.dart';
import 'trim_video_page.dart';

/// Why a post is opened: to change it, to make another one like it, or to give
/// it a time.
enum ComposerOpen { edit, copy, plan }

/// What the composer opens with; [post] when there is one already, [day] when
/// a new one is planned for that day, [shared] when another app sent a file.
typedef ComposerStart = ({
  List<PostChannel> channels,
  SocialPost? post,
  bool canPublish,
  ComposerOpen open,
  DateTime? day,
  SharedFile? shared,
});

/// Makes a post, a Reel or a Story. Pops with the post once the server has it.
class ComposerPage extends StatelessWidget {
  const ComposerPage(this.start, {super.key});
  final ComposerStart start;

  @override
  Widget build(BuildContext context) => BlocProvider<ComposerCubit>(
        create: (_) => getIt<ComposerCubit>(
          param1: <String>[for (final PostChannel c in start.channels) c.id],
          param2: start.post,
        ),
        child: ComposerView(start),
      );
}

@visibleForTesting
class ComposerView extends StatefulWidget {
  const ComposerView(this.start, {this.pick = pickPostMedia, super.key});
  final ComposerStart start;
  final PickPostMedia pick;

  @override
  State<ComposerView> createState() => _ComposerViewState();
}

class _ComposerViewState extends State<ComposerView> {
  late final ComposerCubit _cubit = context.read<ComposerCubit>();
  late final TextEditingController _text = TextEditingController(text: widget.start.post?.caption);
  late final AppLifecycleListener _life =
      AppLifecycleListener(onHide: () => unawaited(_cubit.keep(_text.text, DateTime.now())));

  late final bool _copy = widget.start.open == ComposerOpen.copy;
  late DateTime? _at = _copy ? null : widget.start.post?.scheduledAt;
  late bool _later = _at != null;

  /// What to say about a post that was brought back.
  String? _back;

  /// The button was pressed, so what is missing is said now.
  PostSend? _tried;
  bool _leaving = false;

  Timer? _wait;

  @override
  void initState() {
    super.initState();
    _life;
    final ComposerStart s = widget.start;
    if (_copy) _cubit.asCopy();
    if (s.day != null || s.open == ComposerOpen.plan) _planLater();
    if (s.shared case final SharedFile f) {
      // The page that asks which part comes on top of this one.
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_useShared(f)));
    } else if (s.post == null && s.day == null) {
      unawaited(_restore());
    }
  }

  /// A moment after the last key, so nothing is lost and typing stays smooth.
  void _keepSoon() {
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 700), () => unawaited(_cubit.keep(_text.text, DateTime.now())));
  }

  Future<void> _restore() async {
    final ({String caption, bool hadVideo, bool arrived})? r = await _cubit.restore(DateTime.now());
    if (r == null || !mounted) return;
    final AppLocalizations l = AppLocalizations.of(context)!;
    setState(() {
      if (_text.text.isEmpty) _text.text = r.caption;
      _back = !r.hadVideo
          ? l.pubKept
          : r.arrived
              ? l.pubBack
              : l.pubBackNoVideo;
    });
  }

  @override
  void dispose() {
    _wait?.cancel();
    _life.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _useShared(SharedFile file) async {
    if (!mounted) return;
    _cubit.opening(true);
    final PickedMedia? m = await readShared(context, file);
    if (!mounted) return;
    m == null ? _cubit.opening(false) : await _use(m);
  }

  Future<void> _pick() async {
    FocusScope.of(context).unfocus();
    final ComposerState before = _cubit.state;
    if (before.media is NoMedia) _cubit.opening(true);
    final PickedMedia? m = await widget.pick(context, before.kind);
    if (!mounted) return;
    m == null ? _cubit.opening(false) : await _use(m);
  }

  Future<void> _use(PickedMedia m) async {
    final PostKind kind = _cubit.state.kind;
    if (m.video case final String path) {
      await _cubit.useVideo(
        path,
        title: AppLocalizations.of(context)!.pubUploadTitle,
        choose: (VideoFile whole) async =>
            mounted ? TrimVideoPage.open(context, whole, kind, (double at) => _cubit.still(whole, at)) : null,
      );
    } else {
      await _cubit.usePicture(
        m.picture!,
        choose: (List<int> jpeg) async => mounted ? CutPicturePage.open(context, jpeg, kind) : null,
      );
    }
  }

  List<PostProblem> _problems(ComposerState s, PostSend send) {
    final Iterable<PostChannel> to = widget.start.channels.where((PostChannel c) => s.channelIds.contains(c.id));
    return postProblems(
      send: send,
      kind: s.kind,
      caption: _text.text,
      hasPicture: s.hasPicture,
      hasVideo: s.hasVideo,
      toFacebook: to.any((PostChannel c) => !c.instagram),
      toInstagram: to.any((PostChannel c) => c.instagram),
      video: s.video,
      pictureShape: s.pictureShape,
      at: _at,
      now: DateTime.now(),
    );
  }

  void _send(PostSend send) {
    FocusScope.of(context).unfocus();
    setState(() => _tried = send);
    if (_problems(_cubit.state, send).isEmpty) unawaited(_cubit.send(send, _text.text, at: _at));
  }

  Future<void> _leave() async {
    _wait?.cancel();
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool same = _text.text == (widget.start.post?.caption ?? '') &&
        switch (_cubit.state.media) { PictureMedia() || VideoMedia() => false, _ => _back == null };
    if (!same) {
      final bool? yes = await RqDialog.confirm(
        context: context,
        title: l.pubLeaveAsk,
        message: l.pubLeaveBody,
        confirmLabel: l.pubLeave,
        cancelLabel: l.pubStay,
      );
      if (yes != true) return _keepSoon();
    }
    await _cubit.drop();
    _close(null);
  }

  void _close(SocialPost? post) {
    if (!mounted) return;
    setState(() => _leaving = true);
    // After this frame, so that the page allows it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop(post);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool canPublish = widget.start.canPublish;
    return PopScope<Object?>(
      canPop: _leaving,
      onPopInvokedWithResult: (bool did, _) {
        if (!did && _cubit.state.sending == null) unawaited(_leave());
      },
      child: BlocConsumer<ComposerCubit, ComposerState>(
        listenWhen: (ComposerState a, ComposerState b) =>
            a.done != b.done ||
            a.media.runtimeType != b.media.runtimeType ||
            a.kind != b.kind ||
            a.channelIds != b.channelIds,
        listener: (_, ComposerState s) => s.done == null ? _keepSoon() : _close(s.done),
        builder: (BuildContext context, ComposerState s) {
          final bool idle = s.sending == null;
          final PostSend main = !canPublish
              ? PostSend.draft
              : _later
                  ? PostSend.schedule
                  : PostSend.publish;
          final List<PostProblem> problems = _tried == null ? const <PostProblem>[] : _problems(s, _tried!);
          final List<PostChannel> to =
              widget.start.channels.where((PostChannel c) => s.channelIds.contains(c.id)).toList();
          return Scaffold(
            appBar: RqAppBar(title: widget.start.post == null || _copy ? l.pubNew : l.pubEdit),
            body: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, pageBottomPadding(context)),
              children: <Widget>[
                if (_back != null) ...<Widget>[RqCard(child: Text(_back!)), const SizedBox(height: AppSpacing.lg)],
                RqSegmented(
                  segments: <String>[for (final PostKind k in PostKind.values) kindText(l, k)],
                  index: s.kind.index,
                  onChanged: (int i) => idle ? _cubit.setKind(PostKind.values[i]) : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  switch (s.kind) {
                    PostKind.post => l.pubKindPostHint,
                    PostKind.reel => l.pubKindReelHint,
                    PostKind.story => l.pubKindStoryHint,
                  },
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                if (canPublish)
                  ComposerMediaBox(
                    state: s,
                    onPick: _pick,
                    onRemove: () => unawaited(_cubit.removeMedia()),
                    onAgain: () => unawaited(_cubit.again(title: l.pubUploadTitle)),
                    onCover: (double at) => unawaited(_cubit.cover(at)),
                  )
                else
                  Text(l.pubDraftOnly, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: AppSpacing.lg),
                if (s.kind == PostKind.story)
                  Text(l.pubStoryNoText, style: Theme.of(context).textTheme.bodySmall)
                else
                  RqField(
                    controller: _text,
                    label: l.pubCaption,
                    hint: l.pubCaptionHint,
                    maxLines: 6,
                    enabled: idle,
                    inputFormatters: maxLength(2200),
                    onChanged: (_) {
                      _keepSoon();
                      if (_tried != null) setState(() {});
                    },
                  ),
                if (widget.start.post?.linkUrl case final String link) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  Text(l.pubLinkToo(isolateText(link)), style: Theme.of(context).textTheme.bodySmall),
                ],
                const SizedBox(height: AppSpacing.lg),
                Text(l.pubWhere, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                for (final PostChannel c in widget.start.channels)
                  MergeSemantics(
                    child: Row(children: <Widget>[
                      PageMark(instagram: c.instagram),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: Text(isolateText(c.name))),
                      Switch.adaptive(
                        value: s.channelIds.contains(c.id),
                        onChanged: idle ? (_) => _cubit.toggle(c.id) : null,
                      ),
                    ]),
                  ),
                if (canPublish) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  Text(l.pubWhen, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(spacing: AppSpacing.sm, children: <Widget>[
                    RqChip(label: l.pubWhenNow, selected: !_later, onTap: () => setState(() => _later = false)),
                    RqChip(label: l.pubWhenLater, selected: _later, onTap: _planLater),
                  ]),
                  if (_later) ...<Widget>[const SizedBox(height: AppSpacing.md), _When(_at!, onChanged: _setAt)],
                ],
                const SizedBox(height: AppSpacing.lg),
                for (final PostProblem p in problems) RqInlineError(postProblemText(l, p)),
                if (s.failure != null) RqInlineError(failureText(l, s.failure!)),
                RqButton.primary(
                  label: switch (main) {
                    PostSend.publish => l.pubPublish,
                    PostSend.schedule => l.pubPlan,
                    PostSend.draft => l.pubSaveDraft,
                  },
                  loading: s.sending == main,
                  onPressed: idle && !s.waitsForVideo && !s.opening ? () => _send(main) : null,
                ),
                if (canPublish) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  RqButton.secondary(
                    label: l.pubSaveDraft,
                    loading: s.sending == PostSend.draft,
                    onPressed: idle && !s.waitsForVideo && !s.opening ? () => _send(PostSend.draft) : null,
                  ),
                ],
                if (to.isNotEmpty && (s.media is! NoMedia || s.kind == PostKind.post)) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  RqButton.ghost(
                    label: l.pubPreview,
                    onPressed: () => PostPreviewPage.open(
                      context,
                      PostPreviewPage(kind: s.kind, media: s.media, caption: _text.text, channels: to),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _setAt(DateTime at) => setState(() => _at = at);

  void _planLater() => setState(() {
        final DateTime now = DateTime.now();
        final DateTime day = widget.start.day ?? widget.start.post?.suggestedDay ?? now.add(const Duration(days: 1));
        final DateTime at = DateTime(day.year, day.month, day.day, 18);
        _at ??= at.isAfter(now)
            ? at
            : widget.start.day == null
                ? DateTime(now.year, now.month, now.day + 1, 18)
                : now.add(const Duration(hours: 1));
        _later = true;
      });
}

class _When extends StatelessWidget {
  const _When(this.at, {required this.onChanged});
  final DateTime at;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final DateTime now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    final Widget day = RqDatePicker(
      label: l.pubDay,
      valueLabel: formatDayMonth(at),
      initialDate: at,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 1, now.month, now.day),
      doneLabel: l.close,
      onChanged: (DateTime d) => onChanged(DateTime(d.year, d.month, d.day, at.hour, at.minute)),
    );
    final Widget time = TimeField(
      label: l.pubTime,
      value: '${two(at.hour)}:${two(at.minute)}',
      onChanged: (String t) {
        final List<int> p = t.split(':').map(int.parse).toList();
        onChanged(DateTime(at.year, at.month, at.day, p[0], p[1]));
      },
    );
    const SizedBox gap = SizedBox(width: AppSpacing.md, height: AppSpacing.md);
    // Large text needs the whole width.
    return MediaQuery.textScalerOf(context).scale(1) > 1.3
        ? Column(children: <Widget>[day, gap, time])
        : Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Expanded(child: day),
            gap,
            Expanded(child: time),
          ]);
  }
}
