import 'package:flutter/material.dart';

import '../../../../core/utils/web_link.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/own_way_text.dart';
import '../../../../core/widgets/photo_view_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/chat_card.dart';
import '../../domain/entities/inbox.dart';
import 'chat_cards.dart';
import 'chat_labels.dart';
import 'chat_skin.dart';
import 'shop_cards.dart';

/// One message, drawn like the app it came from.
class ChatBubble extends StatelessWidget {
  const ChatBubble(
    this.message, {
    required this.skin,
    required this.platform,
    this.first = true,
    this.last = true,
    this.newestMine = false,
    this.avatar,
    this.onOptions,
    this.onLike,
    this.onRetry,
    this.onMakeOrder,
    super.key,
  });
  final ChatMessage message;
  final ChatSkin skin;
  final ChatPlatform platform;

  /// Its place in a run of messages by the same side.
  final bool first;
  final bool last;

  /// Our latest message: it carries "Seen" where the bubbles have no ticks.
  final bool newestMine;

  /// Beside the last message of their run, where the app does that.
  final Widget? avatar;
  final VoidCallback? onOptions;

  /// A double tap, as in Instagram and Messenger.
  final VoidCallback? onLike;
  final VoidCallback? onRetry;

  /// Under the customer's cart.
  final VoidCallback? onMakeOrder;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ChatMessage m = message;
    final bool theirs = m.author == ChatAuthor.customer;
    final Color ink = theirs ? skin.theirsInk : skin.mineInk;
    final Color soft = ink.withValues(alpha: 0.72);
    final Radius round = Radius.circular(skin.radius);
    const Radius joined = Radius.circular(5);
    final String? reaction = theirs ? m.reaction : m.customerReaction;
    final Widget bubble = Semantics(
      onLongPressHint: onOptions == null ? null : l.chatMessageOptions,
      child: GestureDetector(
        onLongPress: onOptions,
        onDoubleTap: onLike,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theirs ? skin.theirs : null,
            gradient: theirs
                ? null
                : LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: skin.mine),
            borderRadius: BorderRadiusDirectional.only(
              topStart: theirs && !first ? joined : round,
              bottomStart: theirs && (skin.timeInside ? last : !last) ? joined : round,
              topEnd: !theirs && !first ? joined : round,
              bottomEnd: !theirs && (skin.timeInside ? last : !last) ? joined : round,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 9, AppSpacing.md, 9),
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
              if (m.card is UnsentCard)
                Text(l.chatKindUnsent, style: AppTextStyles.body.copyWith(color: soft, fontStyle: FontStyle.italic))
              else if (m.isPicture)
                _Picture(m.mediaUrl!)
              else if (m.kind != 'text')
                _kind(l, ink),
              if (m.card is! UnsentCard)
                if (m.text case final String text) OwnWayText(text, style: AppTextStyles.body.copyWith(color: ink)),
              if (skin.timeInside) ...<Widget>[
                const SizedBox(height: 2),
                _stamp(l, soft),
              ],
            ]),
          ),
        ),
      ),
    );
    final String? state = skin.timeInside || !newestMine
        ? null
        : switch (m.status) {
            MessageStatus.sending => l.chatStateSending,
            MessageStatus.sent => l.chatStateSent,
            MessageStatus.delivered => l.chatStateDelivered,
            MessageStatus.read => l.chatSeen,
            _ => null,
          };
    final Widget? card = switch (m.card) {
      final AppointmentCard c => AppointmentView(c, platform: platform),
      HiddenCard() => HiddenCardView(platform: platform, mine: !theirs),
      final ProductsCard c => ProductsView(c),
      final CartCard c => CartView(c, onMakeOrder: onMakeOrder),
      final OrderCard c => OrderView(c),
      UnsentCard() || null => null,
    };
    final Color quiet = AppTextStyles.caption.color ?? Theme.of(context).hintColor;
    return Row(
      mainAxisAlignment: theirs ? MainAxisAlignment.start : MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        if (theirs && !skin.timeInside)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
            child: SizedBox(width: 30, child: last ? avatar : null),
          ),
        Flexible(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
            child: Column(
              crossAxisAlignment: theirs ? CrossAxisAlignment.start : CrossAxisAlignment.end,
              children: <Widget>[
                if (m.asked case final AskedProduct product) AskedAbout(product),
                if (card == null)
                  bubble
                else ...<Widget>[
                  GestureDetector(onLongPress: onOptions, child: card),
                  if (skin.timeInside) Padding(padding: const EdgeInsets.only(top: 3), child: _stamp(l, quiet)),
                ],
                if (theirs)
                  if (phoneIn(m.text) case final String phone) PhoneButtons(phone),
                if (reaction != null)
                  Transform.translate(
                    offset: const Offset(0, -8),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: skin.theirs,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: skin.page, width: 2),
                      ),
                      child: Text(reaction, style: const TextStyle(fontSize: 14)),
                    ),
                  ),
                if (!skin.timeInside && (state != null || m.author == ChatAuthor.ai && last))
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                      if (m.author == ChatAuthor.ai) _ByAi(quiet),
                      if (m.author == ChatAuthor.ai && state != null) const SizedBox(width: 6),
                      if (state != null) Text(state, style: AppTextStyles.caption),
                    ]),
                  ),
                if (m.status == MessageStatus.failed && blockedByMeta(m.error))
                  AnswerThere(platform: platform, text: m.text)
                else if (m.status == MessageStatus.failed)
                  Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: <Widget>[
                    Text(m.error == null ? l.chatFailed : '${l.chatFailed}: ${isolateText(m.error!)}',
                        style: AppTextStyles.caption.copyWith(color: AppColors.negative.ink(context))),
                    if (onRetry != null) TextButton(onPressed: onRetry, child: Text(l.chatTryAgain)),
                  ]),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// When, and how far it got.
  Widget _stamp(AppLocalizations l, Color color) => Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        if (message.author == ChatAuthor.ai) ...<Widget>[_ByAi(color), const SizedBox(width: 6)],
        Text(formatTime(message.at), style: AppTextStyles.caption.copyWith(color: color)),
        if (message.author != ChatAuthor.customer) ...<Widget>[const SizedBox(width: 4), _ticks(l, color)],
      ]);

  Widget _ticks(AppLocalizations l, Color color) {
    final (IconData icon, String label, Color c) = switch (message.status) {
      MessageStatus.sending => (Icons.schedule_rounded, l.chatStateSending, color),
      MessageStatus.delivered => (Icons.done_all_rounded, l.chatStateDelivered, color),
      MessageStatus.read => (Icons.done_all_rounded, l.chatStateRead, skin.seen),
      MessageStatus.failed => (Icons.error_outline_rounded, l.chatFailed, AppColors.negative),
      _ => (Icons.done_rounded, l.chatStateSent, color),
    };
    return Icon(icon, size: 16, color: c, semanticLabel: label);
  }

  Widget _kind(AppLocalizations l, Color ink) {
    final ChatMessage m = message;
    final Widget row = Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
      Icon(
          switch (m.kind) {
            'video' => Icons.play_circle_outline_rounded,
            'audio' => Icons.mic_none_rounded,
            'document' => Icons.description_outlined,
            'location' => Icons.location_on_outlined,
            'template' => Icons.article_outlined,
            _ => Icons.info_outline_rounded,
          },
          color: ink),
      const SizedBox(width: AppSpacing.sm),
      Flexible(
        child: Text(m.kind == 'template' ? isolateText(m.templateName ?? '') : kindLabel(l, m.kind),
            style: AppTextStyles.bodyStrong.copyWith(
                color: ink, decoration: m.mediaUrl == null ? null : TextDecoration.underline, decorationColor: ink)),
      ),
    ]);
    if (m.mediaUrl case final String url) {
      // Video, voice and PDF play in the browser: the app has no player.
      return InkWell(
        onTap: () => openWebLink(url, inApp: true),
        child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 48), child: row),
      );
    }
    return Padding(padding: const EdgeInsets.only(bottom: 4), child: row);
  }
}

class _Picture extends StatelessWidget {
  const _Picture(this.url);
  final String url;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: GestureDetector(
        onTap: () => PhotoViewPage.openUrl(context, url, title: l.chatPhoto),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.network(
            url,
            width: 240,
            height: 240,
            fit: BoxFit.cover,
            cacheWidth: (240 * MediaQuery.devicePixelRatioOf(context)).round(),
            semanticLabel: l.chatPhoto,
            frameBuilder: (_, Widget child, int? frame, bool sync) =>
                frame == null && !sync ? const RqSkeleton(width: 240, height: 240, radius: 14) : child,
            errorBuilder: (_, __, ___) =>
                const SizedBox(width: 240, height: 120, child: Icon(Icons.broken_image_outlined, size: 32)),
          ),
        ),
      ),
    );
  }
}

/// Written by Raqimo AI, not by a person.
class _ByAi extends StatelessWidget {
  const _ByAi(this.color);
  final Color color;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        Icon(Icons.auto_awesome_rounded, size: 12, color: color),
        const SizedBox(width: 3),
        Text(AppLocalizations.of(context)!.chatByAi, style: AppTextStyles.caption.copyWith(color: color.ink(context))),
      ]);
}

/// A suggestion the chat has moved past. Sending it now would be out of place.
class OldSuggestion extends StatelessWidget {
  const OldSuggestion({required this.onDrop, super.key});
  final VoidCallback? onDrop;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
      const Icon(Icons.auto_awesome_outlined, size: 14, color: AppColors.brandTeal),
      const SizedBox(width: 6),
      Flexible(child: Text(l.chatSuggestionOld, style: AppTextStyles.caption)),
      if (onDrop != null) TextButton(onPressed: onDrop, child: Text(l.chatDiscard)),
    ]);
  }
}

/// What the AI would answer. Nothing left the phone yet.
class SuggestionCard extends StatelessWidget {
  const SuggestionCard(this.message, {required this.busy, required this.onDrop, this.onSend, this.onEdit, super.key});
  final ChatMessage message;
  final bool busy;
  final VoidCallback onDrop;
  final VoidCallback? onSend;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Row(children: <Widget>[
          const Icon(Icons.auto_awesome_outlined, size: 18, color: AppColors.brandTeal),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(l.chatSuggestion, style: AppTextStyles.caption)),
        ]),
        const SizedBox(height: AppSpacing.sm),
        OwnWayText(message.text ?? '', style: AppTextStyles.body),
        const SizedBox(height: AppSpacing.md),
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
          if (onSend != null)
            RqButton.secondary(
                label: l.chatSend,
                icon: Icons.send_rounded,
                size: RqButtonSize.small,
                expand: false,
                loading: busy,
                onPressed: busy ? null : onSend),
          if (onEdit != null)
            RqButton.ghost(label: l.edit, size: RqButtonSize.small, expand: false, onPressed: busy ? null : onEdit),
          RqButton.ghost(
              label: l.chatDiscard, size: RqButtonSize.small, expand: false, onPressed: busy ? null : onDrop),
        ]),
      ]),
    );
  }
}
