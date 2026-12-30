import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/send_once.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/own_way_text.dart';
import '../../../../core/widgets/photo_picker.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../orders/domain/entities/order.dart' show CommerceOrder;
import '../../domain/entities/chat_card.dart';
import '../../domain/entities/inbox.dart';
import '../../domain/usecases/chat_drafts.dart';
import '../../domain/usecases/inbox_usecases.dart';
import '../cubit/inbox_cubits.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_labels.dart';
import '../widgets/chat_sheets.dart';
import '../widgets/chat_skin.dart';
import '../widgets/inbox_live.dart';
import '../widgets/shop_sheets.dart';

/// One customer's chat: read it and answer.
class ChatPage extends StatelessWidget {
  const ChatPage({required this.chatId, this.reply, this.pick = pickPhoto, super.key});
  final String chatId;

  /// An answer written in the notification: sent at once.
  final String? reply;

  /// Replaced in tests: the camera needs a real phone.
  final Future<PickedPhoto?> Function(BuildContext context,
      {required String title, required int maxBytes, required String tooLarge}) pick;

  @override
  Widget build(BuildContext context) => BlocProvider<ThreadCubit>(
        create: (_) => getIt<ThreadCubit>(param1: chatId)..load(),
        child: Builder(
          builder: (BuildContext ctx) => InboxLive(
            every: const Duration(seconds: 30),
            onNews: () => ctx.read<ThreadCubit>().load(quiet: true),
            child: _View(chatId, pick, reply),
          ),
        ),
      );
}

class _View extends StatefulWidget {
  const _View(this.chatId, this.pick, this.reply);
  final String? reply;
  final String chatId;
  final Future<PickedPhoto?> Function(BuildContext context,
      {required String title, required int maxBytes, required String tooLarge}) pick;

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _busy = false;

  /// The same text or photo tried again must not reach the customer twice.
  final SendOnce _once = SendOnce();

  /// The AI suggestion now being edited: sending approves it with the new text.
  String? _editing;

  final ChatDrafts _drafts = getIt<ChatDrafts>();
  Timer? _keep;

  @override
  void initState() {
    super.initState();
    final Future<LoadState<ThreadView>> ready =
        context.read<ThreadCubit>().stream.firstWhere((LoadState<ThreadView> s) => s is! LoadBusy<ThreadView>);
    if (widget.reply case final String reply) {
      _text.text = reply;
      unawaited(ready.then((_) => _sendReply(), onError: (_) {}));
    } else {
      unawaited(_drafts.read(_id).then((String? kept) {
        if (kept != null && mounted && _text.text.isEmpty) _text.text = kept;
      }));
    }
    _text.addListener(_typed);
  }

  /// What is half written survives a call, another chat or the end of the app.
  void _typed() {
    _keep?.cancel();
    _keep = Timer(const Duration(milliseconds: 700), _keepDraft);
  }

  void _keepDraft() {
    _keep?.cancel();
    // An edited suggestion stays with the AI's card.
    if (_editing == null) unawaited(_drafts.keep(_id, _text.text));
  }

  void _sendReply() {
    if (!mounted) return;
    final LoadState<ThreadView> s = context.read<ThreadCubit>().state;
    if (s is LoadDone<ThreadView> && s.data.canAnswer && s.data.chat.rule(DateTime.now()).canWrite) {
      unawaited(_send());
    } else {
      // The words stay in the field, or are kept until the chat opens again.
      AppSnackbar.error(context, _l.chatReplyNotSent);
    }
  }

  @override
  void dispose() {
    _keepDraft();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  AppLocalizations get _l => AppLocalizations.of(context)!;
  String get _id => widget.chatId;

  /// Runs one request at a time and shows the result. True when it worked.
  /// [offline] is said, or done, when the line dropped.
  Future<bool> _run<T>(Future<Either<Failure, T>> Function() call,
      {String? offline, void Function(Failure)? settled, void Function(T)? then}) async {
    if (_busy) return false;
    setState(() => _busy = true);
    final Either<Failure, T> r = await call();
    if (!mounted) return false;
    await context.read<ThreadCubit>().load(quiet: true);
    if (!mounted) return false;
    setState(() => _busy = false);
    r.fold(
      (Failure f) {
        settled?.call(f);
        final LoadState<ThreadView> now = context.read<ThreadCubit>().state;
        final String why =
            now is LoadDone<ThreadView> ? sendFailureText(_l, f, now.data.chat.platform) : failureText(_l, f);
        AppSnackbar.error(context, f is NetworkFailure ? offline ?? why : why);
      },
      (T value) => then?.call(value),
    );
    return r.isRight();
  }

  Future<void> _send() async {
    final String text = _text.text.trim();
    if (text.isEmpty) return;
    final String? suggestion = _editing;
    final SendToCustomer send = getIt<SendToCustomer>();
    // The text stays until the server has it.
    final bool ok = await _run(
        () => suggestion == null
            ? send.text(_id, text, key: _once.keyFor(text))
            : send.suggestion(suggestion, text: text),
        offline: suggestion == null ? _l.chatNotSentYet : null,
        settled: _once.settle);
    if (!ok || !mounted) return;
    _once.settle(null);
    _text.clear();
    setState(() => _editing = null);
  }

  void _write(String text, {String? suggestion}) {
    _text.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    setState(() => _editing = suggestion);
    _focus.requestFocus();
  }

  Future<void> _add(ThreadView v) async {
    final AddToChat? what = await showAddToChat(context,
        ai: v.aiReady, templates: v.chat.platform == ChatPlatform.whatsapp, orders: v.orders);
    if (what == null || !mounted) return;
    switch (what) {
      case AddToChat.photo:
        await _photo();
      case AddToChat.products:
        // The words already written go above the products, not out a second time.
        final String line = _editing == null ? _text.text.trim() : '';
        final bool sent = await showSendProducts(context, v.chat, text: line);
        if (!mounted) return;
        if (sent && line.isNotEmpty) _text.clear();
        await context.read<ThreadCubit>().load(quiet: true);
      case AddToChat.order:
        await showSendOrder(context, v.chat);
        if (mounted) await context.read<ThreadCubit>().load(quiet: true);
      case AddToChat.savedReply:
        final String? text = await showSavedReplies(context);
        if (text != null && mounted) {
          _write(_text.text.trim().isEmpty ? text : '${_text.text.trim()}\n$text', suggestion: _editing);
        }
      case AddToChat.suggestion:
        await _run(() => getIt<SuggestReply>()(_id), then: (bool person) {
          if (person) AppSnackbar.info(context, _l.chatSuggestHandoff);
        });
      case AddToChat.template:
        await _template();
    }
  }

  Future<void> _photo() async {
    final PickedPhoto? photo = await widget.pick(context,
        title: _l.chatPhoto, maxBytes: SendToCustomer.maxPhotoBytes, tooLarge: _l.chatPhotoTooLarge);
    if (photo == null || !mounted) return;
    final String? caption = await showPhotoToSend(context, MemoryImage(Uint8List.fromList(photo.bytes)));
    if (caption == null || !mounted) return;
    final String key = SendOnce.newKey();
    bool again = true;
    while (again && mounted) {
      again = false;
      Failure? failed;
      await _run(() => getIt<SendToCustomer>().photo(_id, photo, caption: caption.isEmpty ? null : caption, key: key),
          settled: (Failure f) => failed = f);
      if (!mounted || failed is! NetworkFailure) return;
      again = await RqDialog.confirm(
              context: context,
              title: _l.chatPhotoRetryTitle,
              message: _l.chatPhotoRetryBody,
              confirmLabel: _l.retry,
              cancelLabel: _l.cancel) ??
          false;
    }
  }

  /// The order opens as a draft: someone looks at it before stock moves.
  Future<void> _makeOrder(ThreadView v, ChatMessage m, CartCard cart) async {
    String? made;
    await _run(() => getIt<OrderFromCart>()(v.chat, m.id, cart), then: (CommerceOrder o) => made = o.id);
    if (made != null && mounted) await context.push('/orders/$made');
  }

  Future<void> _template() async {
    if (await showTemplates(context, _id) && mounted) await context.read<ThreadCubit>().load(quiet: true);
  }

  Future<void> _message(ThreadView v, ChatMessage m) async {
    final Object? choice = await showMessageOptions(
        context,
        m,
        m.author == ChatAuthor.customer && v.chat.rule(DateTime.now()).canWrite
            ? v.chat.platform.reactions
            : const <String>[]);
    if (!mounted) return;
    switch (choice) {
      case final String emoji:
        await _run(() => getIt<SendToCustomer>().reaction(m.id, emoji.isEmpty ? null : emoji));
      case MessageAction.copy:
        await Clipboard.setData(ClipboardData(text: m.text!));
      case MessageAction.hide:
        final bool sure = await RqDialog.confirm(
                context: context,
                title: _l.chatHideTitle,
                message: _l.chatHideBody,
                confirmLabel: _l.remove,
                destructive: true) ??
            false;
        if (sure && mounted && await _run(() => getIt<HideChatMessage>()(m.id)) && mounted) {
          context.read<ThreadCubit>().forget(m.id);
        }
    }
  }

  Future<void> _options(ThreadView v) async {
    final ChatOption? o = await showChatOptions(context, v.chat, canAnswer: v.canAnswer);
    if (o == null || !mounted) return;
    final ManageChat manage = getIt<ManageChat>();
    switch (o) {
      case ChatOption.done:
        if (await _run(() => manage.setOpen(_id, open: false)) && mounted) {
          AppSnackbar.success(context, _l.chatMarkedDone);
          if (context.canPop()) context.pop();
        }
      case ChatOption.reopen:
        await _run(() => manage.setOpen(_id, open: true));
      case ChatOption.ai:
        await _run(() => manage.pauseAi(_id, paused: !v.chat.aiPaused));
      case ChatOption.assign:
        final String? who = await showAssignee(context);
        if (who != null && mounted) await _run(() => manage.assign(_id, who.isEmpty ? null : who));
      case ChatOption.customer:
        await context.push('/people/${v.chat.customerId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = _l;
    return BlocBuilder<ThreadCubit, LoadState<ThreadView>>(
      builder: (BuildContext context, LoadState<ThreadView> s) => Scaffold(
        appBar: RqAppBar(
          title: l.chatTitle,
          header: s is LoadDone<ThreadView> ? _header(l, s.data) : null,
          actions: <Widget>[
            if (s is LoadDone<ThreadView> && s.data.chat.phone != null)
              RqIconChip(
                tooltip: l.chatCall,
                onTap: () => launchUrl(Uri(scheme: 'tel', path: s.data.chat.phone!.replaceAll(' ', ''))),
                child: const Icon(Icons.phone_outlined),
              ),
            if (s is LoadDone<ThreadView>)
              RqIconChip(
                  tooltip: l.chatOptions, onTap: () => _options(s.data), child: const Icon(Icons.more_horiz_rounded)),
          ],
        ),
        body: switch (s) {
          LoadBusy<ThreadView>() => const Padding(padding: AppSpacing.page, child: RqSkeletonList()),
          LoadFailed<ThreadView>(:final Failure failure) => RqErrorState(
              title: l.chatOneError,
              message: failureText(l, failure),
              retryLabel: l.retry,
              onRetry: context.read<ThreadCubit>().load),
          LoadDone<ThreadView>(:final ThreadView data) => _chat(l, data),
        },
      ),
    );
  }

  /// Who it is and in which app, at the start as in every chat app.
  Widget _header(AppLocalizations l, ThreadView v) {
    final String name = v.chat.name ?? l.chatUnknown;
    return Semantics(
      button: true,
      label: l.chatHeader(isolateText(name), v.chat.platform.label),
      excludeSemantics: true,
      child: InkWell(
        onTap: () => _options(v),
        borderRadius: BorderRadius.circular(14),
        child: Row(children: <Widget>[
          ChatAvatar(v.chat, size: 38),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: <Widget>[
              OwnWayText(name, style: AppTextStyles.bodyStrong, maxLines: 1),
              Text(v.chat.platform.label, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _chat(AppLocalizations l, ThreadView v) {
    final ReplyRule rule = v.chat.rule(DateTime.now());
    final ChatSkin skin = ChatSkin.of(context, v.chat.platform);
    final List<ChatMessage> all = v.messages;
    return Column(children: <Widget>[
      Expanded(
        child: ColoredBox(
          color: skin.page,
          child: all.isEmpty
              ? Center(child: Text(l.chatNoText, style: AppTextStyles.body))
              : NotificationListener<ScrollNotification>(
                  // The page above is fetched before the thumb gets there. The
                  // list grows at its far end, so nothing jumps.
                  onNotification: (ScrollNotification n) {
                    if (v.older == OlderMessages.waiting && n.metrics.extentAfter < 800) {
                      context.read<ThreadCubit>().loadOlder();
                    }
                    return false;
                  },
                  child: ListView.builder(
                    // From the bottom, so it opens on the newest and the keyboard
                    // pushes it up.
                    reverse: true,
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md,
                        v.canAnswer ? AppSpacing.md : pageBottomPadding(context)),
                    itemCount: all.length + (v.older == OlderMessages.none ? 0 : 1),
                    itemBuilder: (_, int back) =>
                        back == all.length ? _above(l, v.older) : _item(l, v, all.length - 1 - back, skin, rule),
                  )),
        ),
      ),
      if (v.canAnswer) _answer(l, v, rule, skin),
    ]);
  }

  Widget _above(AppLocalizations l, OlderMessages older) => older == OlderMessages.failed
      ? RqButton.ghost(label: l.chatOlderError, onPressed: context.read<ThreadCubit>().loadOlder)
      : const Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child:
              Center(child: SizedBox.square(dimension: 22, child: CircularProgressIndicator.adaptive(strokeWidth: 2))),
        );

  /// A day, or in Messenger and Instagram also a time after a pause.
  String? _divider(AppLocalizations l, List<ChatMessage> all, int i, ChatSkin skin) {
    final DateTime at = all[i].at;
    final bool newDay = i == 0 || !sameDay(at, all[i - 1].at);
    if (skin.timeInside) return newDay ? chatDay(l, at) : null;
    if (newDay) return '${chatDay(l, at)} · ${formatTime(at)}';
    return at.difference(all[i - 1].at).inMinutes >= 15 ? formatTime(at) : null;
  }

  static bool _together(ChatMessage a, ChatMessage b) =>
      a.author == b.author && a.status != MessageStatus.suggestion && b.status != MessageStatus.suggestion;

  Widget _item(AppLocalizations l, ThreadView v, int i, ChatSkin skin, ReplyRule rule) {
    final List<ChatMessage> all = v.messages;
    final ChatMessage m = all[i];
    final String? divider = _divider(l, all, i, skin);
    final bool last = i == all.length - 1 || !_together(m, all[i + 1]) || _divider(l, all, i + 1, skin) != null;
    return Column(
      key: ValueKey<String>(m.id),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (divider != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Text(divider, style: AppTextStyles.caption, textAlign: TextAlign.center),
          ),
        Padding(
          padding: EdgeInsets.only(bottom: last ? 10 : 3),
          child: m.status == MessageStatus.suggestion
              ? _suggestion(v, i, rule)
              : ChatBubble(
                  m,
                  skin: skin,
                  platform: v.chat.platform,
                  first: i == 0 || divider != null || !_together(all[i - 1], m),
                  last: last,
                  newestMine: m.author != ChatAuthor.customer &&
                      !all.skip(i + 1).any((ChatMessage x) => x.status != MessageStatus.suggestion),
                  avatar: ExcludeSemantics(child: ChatAvatar(v.chat, size: 30, badge: false)),
                  onOptions: v.canAnswer && !m.isMetaCard ? () => _message(v, m) : null,
                  onLike: v.canAnswer &&
                          rule.canWrite &&
                          !skin.timeInside &&
                          m.author == ChatAuthor.customer &&
                          !m.isMetaCard
                      ? () => _like(m)
                      : null,
                  onMakeOrder: switch (m.card) {
                    final CartCard cart when v.makesOrders && !_busy => () => _makeOrder(v, m, cart),
                    _ => null,
                  },
                  onRetry:
                      v.canAnswer && rule.canWrite && m.kind == 'text' && m.text != null ? () => _write(m.text!) : null,
                ),
        ),
      ],
    );
  }

  /// A second double tap takes the heart back.
  Future<void> _like(ChatMessage m) {
    unawaited(HapticFeedback.lightImpact());
    return _run(() => getIt<SendToCustomer>().reaction(m.id, m.reaction == '❤️' ? null : '❤️'));
  }

  Widget _suggestion(ThreadView v, int i, ReplyRule rule) {
    final ChatMessage m = v.messages[i];
    void drop() => _run(() => getIt<HideChatMessage>().suggestion(m.id));
    if (v.messages.skip(i + 1).any((ChatMessage x) => x.status != MessageStatus.suggestion)) {
      return OldSuggestion(onDrop: v.canAnswer && !_busy ? drop : null);
    }
    final bool can = rule.canWrite && v.canAnswer;
    return SuggestionCard(
      m,
      busy: _busy || !v.canAnswer,
      onSend: can ? () => _run(() => getIt<SendToCustomer>().suggestion(m.id)) : null,
      onEdit: can ? () => _write(m.text ?? '', suggestion: m.id) : null,
      onDrop: drop,
    );
  }

  Widget _answer(AppLocalizations l, ThreadView v, ReplyRule rule, ChatSkin skin) {
    if (!rule.canWrite) {
      final bool template = rule == ReplyRule.templateOnly;
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
          child: RqCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
              Text(localDigits(template ? l.chatRuleTemplate : l.chatRuleClosed), style: AppTextStyles.body),
              if (template) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                RqButton.primary(label: l.chatTemplate, icon: Icons.article_outlined, onPressed: _template),
              ],
            ]),
          ),
        ),
      );
    }
    final String? note = _editing != null
        ? l.chatSuggestionEditing
        : rule == ReplyRule.personOnly
            ? localDigits(l.chatRulePerson(formatDateTime(v.chat.personUntil!)))
            : null;
    return ChatComposer(
      controller: _text,
      focus: _focus,
      busy: _busy,
      note: note,
      onCloseNote: _editing == null
          ? null
          : () {
              _text.clear();
              setState(() => _editing = null);
            },
      skin: skin,
      onCamera: _photo,
      onAdd: () => _add(v),
      onSend: _send,
    );
  }
}
