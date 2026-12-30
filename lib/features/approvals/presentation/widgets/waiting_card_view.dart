import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/own_way_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../ai_chat/presentation/ai_action_label.dart';
import '../../../attendance/presentation/leave_label.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/waiting_card.dart';

/// What the two buttons say, and the colour and icon of the matter.
({String yes, String no, IconData icon, Color color}) waitingLook(AppLocalizations l, WaitingCard c) => switch (c) {
      WaitingCard(source: WaitingSource.leave) => (
          yes: l.attendanceApprove,
          no: l.attendanceReject,
          icon: Icons.beach_access_outlined,
          color: AppColors.brandTeal
        ),
      WaitingCard(source: WaitingSource.ai) => (
          yes: c.kind == 'draft_social_post' ? l.waitYesSaveDraft : l.waitYesDo,
          no: l.cancel,
          icon: Icons.auto_awesome_outlined,
          color: AppColors.brandBlue
        ),
      _ => switch (c.kind) {
          'sale' => (
              yes: c.isQuote ? l.waitYesQuote : l.waitYesOrder,
              no: l.waitRefuse,
              icon: Icons.shopping_bag_outlined,
              color: AppColors.moneyIn
            ),
          'purchase' => (
              yes: l.waitYesBuy,
              no: l.waitNotNow,
              icon: Icons.inventory_2_outlined,
              color: AppColors.moneyOut
            ),
          'cost' => (
              yes: l.waitYesKeep,
              no: l.waitNoStop,
              icon: Icons.event_repeat_outlined,
              color: AppColors.moneyOut
            ),
          'returning' => (
              yes: l.waitYesContact,
              no: l.waitNo,
              icon: Icons.person_outline_rounded,
              color: AppColors.brandTeal
            ),
          'ads' => (yes: l.waitYesDraft, no: l.waitSkip, icon: Icons.campaign_outlined, color: AppColors.brandBlue),
          'season' => (
              yes: l.waitYesPrepare,
              no: l.waitSkip,
              icon: Icons.calendar_month_outlined,
              color: AppColors.brandTeal
            ),
          _ => (yes: l.attendanceApprove, no: l.waitRefuse, icon: Icons.rule_rounded, color: AppColors.brandBlue),
        },
    };

/// One question: what it is about, what a yes does, how long there is to answer.
class WaitingCardView extends StatelessWidget {
  const WaitingCardView({
    required this.card,
    required this.now,
    required this.busy,
    required this.onYes,
    required this.onNo,
    super.key,
  });

  final WaitingCard card;
  final DateTime now;
  final bool busy;
  final VoidCallback onYes;
  final VoidCallback onNo;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Color soft =
        Theme.of(context).brightness == Brightness.dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final TextStyle small = AppTextStyles.caption.copyWith(color: soft);
    final ({Color color, IconData icon, String no, String yes}) look = waitingLook(l, card);
    final (String title, String detail) = _words(l);
    final bool closed = busy || card.ended(now);
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          _TimeRing(card: card, now: now, icon: look.icon, color: look.color),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(title, style: AppTextStyles.bodyStrong),
              if (detail.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                Text(detail, style: small),
              ],
              if (card.timeLeft(now) case final Duration left) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _left(l, left),
                  style: small.copyWith(color: left.inMinutes < 60 ? AppColors.warning : soft),
                ),
              ],
            ]),
          ),
        ]),
        if (card.lines.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          for (final WaitingLine line in card.lines) _Line(line: line, currency: card.currency ?? 'EGP'),
          if (card.total case final double total)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Row(children: <Widget>[
                Expanded(child: Text(l.waitTotal, style: small)),
                Text(formatMoney(total, currencyCode: card.currency ?? 'EGP'), style: AppTextStyles.bodyStrong),
              ]),
            ),
        ],
        for (final String extra in <String>[
          if (card.address case final String a) l.waitTo(isolateText(a)),
          if (card.startWeek case final String w)
            l.waitWeek(DateTime.tryParse(w) == null ? isolateText(w) : formatDate(DateTime.parse(w))),
          if (card.notes case final String n) isolateText(n),
        ])
          Padding(padding: const EdgeInsets.only(top: AppSpacing.sm), child: Text(extra, style: small)),
        if (card.caption case final String caption) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          OwnWayText(caption, maxLines: 8, style: AppTextStyles.body),
        ],
        if (card.conversationId case final String chat)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: RqButton.ghost(
              label: l.waitOpenChat,
              icon: Icons.forum_outlined,
              onPressed: () => context.push('/messages/$chat'),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        Row(children: <Widget>[
          Expanded(
            child: RqButton.secondary(label: look.yes, loading: busy, onPressed: closed ? null : onYes),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: RqButton.ghost(label: look.no, expand: true, onPressed: closed ? null : onNo)),
        ]),
      ]),
    );
  }

  (String, String) _words(AppLocalizations l) {
    if (card.leave case final LeaveRequest r) {
      final String dates = r.days == 1 ? formatDate(r.start) : '${formatDayMonth(r.start)} – ${formatDate(r.end)}';
      return (
        l.waitLeaveTitle(isolateText(r.employeeName ?? l.waitLeaveSomeone)),
        <String>[
          leaveKindLabel(l, r.kind),
          dates,
          l.attDays(r.days),
          if (r.reason case final String why when why.isNotEmpty) isolateText(why),
        ].join(' · '),
      );
    }
    final String title = card.title.of(l.localeName);
    final String detail = card.detail.of(l.localeName);
    return (
      localDigits(title.isEmpty ? l.waitAiTitle : title),
      // A card without a summary carries the code name of its tool.
      localDigits(detail == card.kind ? aiActionLabel(l, card.kind) ?? '' : detail),
    );
  }

  static String _left(AppLocalizations l, Duration d) => d <= Duration.zero
      ? l.waitTimeUp
      : localDigits(switch (d) {
          Duration(inHours: < 1) => l.waitMinutesLeft(d.inMinutes + 1),
          Duration(inHours: < 48) => l.waitHoursLeft(d.inHours),
          _ => l.waitDaysLeft(d.inDays),
        });
}

/// The icon inside a ring that empties as the time to answer runs out.
class _TimeRing extends StatelessWidget {
  const _TimeRing({required this.card, required this.now, required this.icon, required this.color});
  final WaitingCard card;
  final DateTime now;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final Duration? left = card.timeLeft(now);
    if (left == null) return RqIconTile(icon: icon, color: color, size: 44);
    final Color ring = left.inMinutes < 60 ? AppColors.warning : color;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 44,
        child: Stack(alignment: Alignment.center, children: <Widget>[
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: card.shareLeft(now),
              strokeWidth: 3,
              color: ring,
              backgroundColor: ring.withValues(alpha: 0.18),
            ),
          ),
          Icon(icon, size: 20, color: ring),
        ]),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.line, required this.currency});
  final WaitingLine line;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final double? price = line.unitPrice;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Expanded(
          child: Text('${formatNumber(line.quantity)} × ${isolateText(line.name)}', style: AppTextStyles.body),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          price == null ? l.waitNeedsPrice : formatMoney(price * line.quantity, currencyCode: currency),
          style: AppTextStyles.body.copyWith(color: price == null ? AppColors.warning : null),
        ),
      ]),
    );
  }
}
