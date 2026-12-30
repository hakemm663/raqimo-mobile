import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/web_link.dart';
import '../../../../core/utils/whatsapp.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/chat_card.dart';
import '../../domain/entities/inbox.dart';
import 'chat_labels.dart';

/// Where the business reads this customer without Raqimo. A phone with the app
/// opens it there. Messenger of a page is answered in Meta's Business Suite.
Future<void> openMetaInbox(BuildContext context, ChatPlatform platform) async {
  final String failed = AppLocalizations.of(context)!.errorTryAgain;
  final String inbox = platform == ChatPlatform.instagram
      ? 'https://www.instagram.com/direct/inbox/'
      : 'https://business.facebook.com/latest/inbox/messenger';
  if (!await openWebLink(inbox) && context.mounted) AppSnackbar.error(context, failed);
}

/// The solid box every card stands in, inside or instead of a bubble.
class ChatCardBox extends StatelessWidget {
  const ChatCardBox({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: RqCard(padding: const EdgeInsets.all(AppSpacing.md), child: child),
      );
}

class AppointmentView extends StatelessWidget {
  const AppointmentView(this.card, {required this.platform, super.key});
  final AppointmentCard card;
  final ChatPlatform platform;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Color color = switch (card.state) {
      AppointmentState.requested => AppColors.warning,
      AppointmentState.confirmed => AppColors.positive,
      AppointmentState.declined || AppointmentState.cancelled => AppColors.brandBlue,
    };
    final String time = <String>[formatTime(card.start), if (card.end != null) formatTime(card.end!)].join(' - ');
    return ChatCardBox(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        _Head(
          icon: RqIconTile(icon: Icons.calendar_month_outlined, color: color),
          title: appointmentLabel(l, card.state),
          lines: <String>['${formatWeekday(card.start)} · ${formatDate(card.start)}', time],
        ),
        if (card.state == AppointmentState.requested) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          RqButton.secondary(
            label: l.cardApptConfirm,
            size: RqButtonSize.small,
            onPressed: () => openMetaInbox(context, platform),
          ),
        ],
      ]),
    );
  }
}

class HiddenCardView extends StatelessWidget {
  const HiddenCardView({required this.platform, required this.mine, super.key});
  final ChatPlatform platform;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String app = platform.label;
    return ChatCardBox(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        _Head(
          icon:
              SvgPicture.asset('assets/icons/${platform.name}.svg', width: 32, height: 32, excludeFromSemantics: true),
          title: mine ? l.cardHiddenMine(app) : l.cardHiddenTheirs(app),
          lines: <String>[l.cardHiddenBody(app)],
        ),
        const SizedBox(height: AppSpacing.sm),
        RqButton.secondary(
          label: l.cardOpenIn(app),
          size: RqButtonSize.small,
          onPressed: () => openMetaInbox(context, platform),
        ),
      ]),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head({required this.icon, required this.title, required this.lines});
  final Widget icon;
  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        icon,
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(title, style: AppTextStyles.bodyStrong),
            for (final String line in lines) Text(line, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      ]);
}

/// Under a message that is only a phone number.
class PhoneButtons extends StatelessWidget {
  const PhoneButtons(this.phone, {super.key});

  /// With its country code, without a plus.
  final String phone;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs, children: <Widget>[
        RqButton.secondary(
          label: 'WhatsApp',
          icon: Icons.chat_outlined,
          size: RqButtonSize.small,
          expand: false,
          onPressed: () => openWebLink(whatsAppUri('', phone: phone).toString()),
        ),
        RqButton.secondary(
          label: l.chatCall,
          icon: Icons.phone_outlined,
          size: RqButtonSize.small,
          expand: false,
          onPressed: () => launchUrl(Uri(scheme: 'tel', path: '+$phone')),
        ),
      ]),
    );
  }
}

/// Meta refused the reply, and it is nobody's mistake: answer in Meta's own app.
class AnswerThere extends StatelessWidget {
  const AnswerThere({required this.platform, required this.text, super.key});
  final ChatPlatform platform;
  final String? text;

  Future<void> _go(BuildContext context) async {
    if (text != null) {
      await Clipboard.setData(ClipboardData(text: text!));
      if (!context.mounted) return;
      AppSnackbar.info(context, AppLocalizations.of(context)!.cardReplyCopied);
    }
    await openMetaInbox(context, platform);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: ChatCardBox(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          Text(l.cardBlocked(platform.label)),
          const SizedBox(height: AppSpacing.sm),
          RqButton.secondary(
            label: text == null ? l.cardOpenIn(platform.label) : l.cardCopyOpen(platform.label),
            size: RqButtonSize.small,
            onPressed: () => _go(context),
          ),
        ]),
      ),
    );
  }
}
