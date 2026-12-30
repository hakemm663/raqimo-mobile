import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/own_way_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/domain/usecases/workspace_usecases.dart';
import '../../domain/entities/inbox.dart';
import '../../domain/usecases/inbox_usecases.dart';

enum AddToChat { photo, products, order, savedReply, suggestion, template }

typedef _Row<T> = ({T value, IconData icon, String title, String? subtitle});

Widget _rows<T>(BuildContext ctx, List<_Row<T>> rows) => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      for (final _Row<T> r in rows)
        RqListRow(
          leading: RqIconTile(icon: r.icon, color: AppColors.brandBlue),
          title: r.title,
          subtitle: r.subtitle,
          showChevron: false,
          onTap: () => Navigator.of(ctx).pop(r.value),
        ),
    ]);

Future<AddToChat?> showAddToChat(BuildContext context,
    {required bool ai, required bool templates, required bool orders}) {
  final AppLocalizations l = AppLocalizations.of(context)!;
  return RqSheet.show<AddToChat>(
    context: context,
    title: l.chatAdd,
    contentPadding: RqSheet.listPadding,
    builder: (BuildContext ctx) => _rows<AddToChat>(ctx, <_Row<AddToChat>>[
      (value: AddToChat.photo, icon: Icons.photo_camera_outlined, title: l.chatPhoto, subtitle: null),
      (value: AddToChat.products, icon: Icons.inventory_2_outlined, title: l.chatKindProduct, subtitle: null),
      if (orders) (value: AddToChat.order, icon: Icons.receipt_long_outlined, title: l.chatKindOrder, subtitle: null),
      (value: AddToChat.savedReply, icon: Icons.bookmark_border_rounded, title: l.chatSaved, subtitle: null),
      if (ai) (value: AddToChat.suggestion, icon: Icons.auto_awesome_outlined, title: l.chatSuggest, subtitle: null),
      if (templates) (value: AddToChat.template, icon: Icons.article_outlined, title: l.chatTemplate, subtitle: null),
    ]),
  );
}

/// The text of the saved reply someone chose.
Future<String?> showSavedReplies(BuildContext context) => RqSheet.show<String>(
      context: context,
      title: AppLocalizations.of(context)!.chatSaved,
      contentPadding: RqSheet.listPadding,
      builder: (BuildContext ctx) => SheetLoad<List<SavedReply>>(
        load: getIt<GetSavedReplies>().call,
        builder: (List<SavedReply> replies) => replies.isEmpty
            ? SheetNote(AppLocalizations.of(ctx)!.chatSavedEmpty)
            : _rows<String>(ctx, <_Row<String>>[
                for (final SavedReply r in replies)
                  (
                    value: r.text,
                    icon: Icons.bookmark_border_rounded,
                    title: isolateText(r.shortcut),
                    subtitle: isolateText(r.text)
                  ),
              ]),
      ),
    );

/// The new person's id, or an empty string for nobody. Null when closed.
Future<String?> showAssignee(BuildContext context) => RqSheet.show<String>(
      context: context,
      title: AppLocalizations.of(context)!.chatAskChoose,
      contentPadding: RqSheet.listPadding,
      builder: (BuildContext ctx) => SheetLoad<List<TeamMember>>(
        load: () => getIt<GetTeam>()(const NoParams()),
        builder: (List<TeamMember> team) => _rows<String>(ctx, <_Row<String>>[
          for (final TeamMember m in team)
            // Others cannot open the inbox, so a chat given to them is lost.
            if (m.role == WorkRole.owner || m.role == WorkRole.admin || m.role == WorkRole.sales)
              (value: m.userId, icon: Icons.person_outline_rounded, title: isolateText(m.label), subtitle: m.jobTitle),
          (value: '', icon: Icons.person_off_outlined, title: AppLocalizations.of(ctx)!.chatNobody, subtitle: null),
        ]),
      ),
    );

enum MessageAction { copy, hide }

/// An emoji, a [MessageAction], or null. An empty string takes ours back.
Future<Object?> showMessageOptions(BuildContext context, ChatMessage m, List<String> reactions) {
  final AppLocalizations l = AppLocalizations.of(context)!;
  return RqSheet.show<Object>(
    context: context,
    title: l.chatMessageOptions,
    contentPadding: RqSheet.listPadding,
    builder: (BuildContext ctx) => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      if (reactions.isNotEmpty)
        Wrap(spacing: AppSpacing.sm, children: <Widget>[
          for (final String e in reactions)
            RqChip(label: e, selected: m.reaction == e, onTap: () => Navigator.of(ctx).pop(m.reaction == e ? '' : e)),
        ]),
      if (m.text != null)
        RqListRow(
          leading: const RqIconTile(icon: Icons.copy_rounded, color: AppColors.brandBlue),
          title: l.chatCopy,
          showChevron: false,
          onTap: () => Navigator.of(ctx).pop(MessageAction.copy),
        ),
      RqListRow(
        leading: const RqIconTile(icon: Icons.delete_outline_rounded, color: AppColors.negative),
        title: l.chatHide,
        subtitle: l.chatHideBody,
        showChevron: false,
        onTap: () => Navigator.of(ctx).pop(MessageAction.hide),
      ),
    ]),
  );
}

enum ChatOption { done, reopen, ai, assign, customer }

Future<ChatOption?> showChatOptions(BuildContext context, Chat c, {required bool canAnswer}) {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final String? until =
      c.windowOpen && c.windowClosesAt != null ? l.chatWindowEnds(formatDateTime(c.windowClosesAt!)) : null;
  return RqSheet.show<ChatOption>(
    context: context,
    title: l.chatOptions,
    contentPadding: RqSheet.listPadding,
    builder: (BuildContext ctx) =>
        Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      if (until != null) SheetNote(until),
      if (c.handoffReason case final String why when c.needsPerson)
        SheetNote('${l.chatNeedsPerson}: ${isolateText(why)}'),
      if (canAnswer) ...<Widget>[
        RqListRow(
          leading: const RqIconTile(icon: Icons.person_outline_rounded, color: AppColors.brandTeal),
          title: l.chatAssignee,
          subtitle: c.assigneeId == null ? l.chatNobody : null,
          trailing: c.assigneeId == null ? null : _Name(c.assigneeId!),
          onTap: () => Navigator.of(ctx).pop(ChatOption.assign),
        ),
        if (c.aiOn)
          RqListRow(
            leading: const RqIconTile(icon: Icons.auto_awesome_outlined, color: AppColors.brandTeal),
            title: l.chatAiReplies,
            subtitle: c.aiPaused ? l.chatAiPaused : null,
            trailing: IgnorePointer(child: Switch.adaptive(value: !c.aiPaused, onChanged: (_) {})),
            showChevron: false,
            onTap: () => Navigator.of(ctx).pop(ChatOption.ai),
          ),
      ],
      if (c.customerId != null)
        RqListRow(
          leading: const RqIconTile(icon: Icons.badge_outlined, color: AppColors.brandTeal),
          title: l.chatCustomer,
          onTap: () => Navigator.of(ctx).pop(ChatOption.customer),
        ),
      if (canAnswer)
        RqListRow(
          leading: RqIconTile(
              icon: c.isOpen ? Icons.check_circle_outline_rounded : Icons.replay_rounded, color: AppColors.positive),
          title: c.isOpen ? l.chatMarkDone : l.chatReopen,
          showChevron: false,
          onTap: () => Navigator.of(ctx).pop(c.isOpen ? ChatOption.done : ChatOption.reopen),
        ),
    ]),
  );
}

/// The caption, possibly empty, when the person confirms the photo.
Future<String?> showPhotoToSend(BuildContext context, ImageProvider photo) => RqSheet.show<String>(
      context: context,
      title: AppLocalizations.of(context)!.chatPhotoSend,
      builder: (_) => _PhotoToSend(photo),
    );

class _PhotoToSend extends StatefulWidget {
  const _PhotoToSend(this.photo);
  final ImageProvider photo;

  @override
  State<_PhotoToSend> createState() => _PhotoToSendState();
}

class _PhotoToSendState extends State<_PhotoToSend> {
  final TextEditingController _caption = TextEditingController();

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image(image: widget.photo, height: 220, fit: BoxFit.cover, semanticLabel: l.chatPhoto),
      ),
      const SizedBox(height: AppSpacing.lg),
      RqField(label: l.chatCaption, controller: _caption),
      const SizedBox(height: AppSpacing.lg),
      RqButton.primary(
          label: l.chatSend,
          icon: Icons.send_rounded,
          onPressed: () => Navigator.of(context).pop(_caption.text.trim())),
    ]);
  }
}

/// Fills in an approved template and sends it. True once it is sent.
Future<bool> showTemplates(BuildContext context, String chatId) async =>
    await RqSheet.show<bool>(
      context: context,
      title: AppLocalizations.of(context)!.chatTemplate,
      builder: (BuildContext ctx) => SheetLoad<List<ChatTemplate>>(
        load: () => getIt<GetChatTemplates>()(chatId),
        builder: (List<ChatTemplate> all) =>
            all.isEmpty ? SheetNote(AppLocalizations.of(ctx)!.chatTemplatesEmpty) : _Templates(chatId, all),
      ),
    ) ??
    false;

class _Templates extends StatefulWidget {
  const _Templates(this.chatId, this.all);
  final String chatId;
  final List<ChatTemplate> all;

  @override
  State<_Templates> createState() => _TemplatesState();
}

class _TemplatesState extends State<_Templates> {
  ChatTemplate? _chosen;
  List<TextEditingController> _blanks = <TextEditingController>[];
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final TextEditingController c in _blanks) {
      c.dispose();
    }
    super.dispose();
  }

  void _choose(ChatTemplate t) => setState(() {
        _chosen = t;
        _blanks = <TextEditingController>[for (int i = 0; i < t.blanks; i++) TextEditingController()];
      });

  List<String> get _values => <String>[for (final TextEditingController c in _blanks) c.text];

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final Either<Failure, void> r = await getIt<SendToCustomer>().template(widget.chatId, _chosen!, _values);
    if (!mounted) return;
    final AppLocalizations l = AppLocalizations.of(context)!;
    r.fold(
      (Failure f) => setState(() {
        _busy = false;
        _error = f is NetworkFailure ? l.chatMaybeSent : failureText(l, f);
      }),
      (_) => Navigator.of(context).pop(true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ChatTemplate? t = _chosen;
    if (t == null) {
      return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        for (final ChatTemplate x in widget.all)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: RqCard(
              onTap: () => _choose(x),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                Text('${x.name.replaceAll('_', ' ')} · ${x.language}',
                    style: AppTextStyles.caption, textDirection: TextDirection.ltr),
                OwnWayText(x.body, style: AppTextStyles.body),
              ]),
            ),
          ),
      ]);
    }
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      // What the customer will read, as it is filled in.
      RqCard(child: OwnWayText(t.filled(_values), style: AppTextStyles.body)),
      for (final (int i, TextEditingController c) in _blanks.indexed) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        RqField(label: localDigits(l.chatBlank('${i + 1}')), controller: c, onChanged: (_) => setState(() {})),
      ],
      if (_error case final String e) ...<Widget>[const SizedBox(height: AppSpacing.md), RqInlineError(e)],
      const SizedBox(height: AppSpacing.lg),
      RqButton.primary(
        label: l.chatSend,
        icon: Icons.send_rounded,
        loading: _busy,
        onPressed: _busy || _values.any((String v) => v.trim().isEmpty) ? null : _send,
      ),
    ]);
  }
}

/// Plain words in a sheet of rows.
class SheetNote extends StatelessWidget {
  const SheetNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.md),
        child: Text(text, style: AppTextStyles.body),
      );
}

class _Name extends StatefulWidget {
  const _Name(this.userId);
  final String userId;

  @override
  State<_Name> createState() => _NameState();
}

class _NameState extends State<_Name> {
  late final Future<Either<Failure, List<TeamMember>>> _team = getIt<GetTeam>()(const NoParams());

  @override
  Widget build(BuildContext context) => FutureBuilder<Either<Failure, List<TeamMember>>>(
        future: _team,
        builder: (_, AsyncSnapshot<Either<Failure, List<TeamMember>>> s) {
          final Iterable<TeamMember> who =
              s.data?.toNullable()?.where((TeamMember m) => m.userId == widget.userId) ?? const <TeamMember>[];
          return ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 130),
            child: Text(
                who.isNotEmpty
                    ? isolateText(who.first.label)
                    // The team is here and they are not in it.
                    : s.data?.isRight() ?? false
                        ? AppLocalizations.of(context)!.chatFormerMember
                        : '',
                style: AppTextStyles.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          );
        },
      );
}

/// Loads what a sheet lists, once.
/// A sheet that reads something first.
class SheetLoad<T> extends StatefulWidget {
  const SheetLoad({required this.load, required this.builder, super.key});
  final Future<Either<Failure, T>> Function() load;
  final Widget Function(T data) builder;

  @override
  State<SheetLoad<T>> createState() => _SheetLoadState<T>();
}

class _SheetLoadState<T> extends State<SheetLoad<T>> {
  late Future<Either<Failure, T>> _data = widget.load();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return FutureBuilder<Either<Failure, T>>(
      future: _data,
      builder: (_, AsyncSnapshot<Either<Failure, T>> s) => s.connectionState != ConnectionState.done || s.data == null
          ? const Padding(padding: AppSpacing.page, child: RqSkeleton(height: 120, radius: 20))
          : s.data!.fold(
              (Failure f) => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
                RqInlineError(failureText(l, f)),
                RqButton.ghost(label: l.retry, onPressed: () => setState(() => _data = widget.load())),
              ]),
              widget.builder,
            ),
    );
  }
}
