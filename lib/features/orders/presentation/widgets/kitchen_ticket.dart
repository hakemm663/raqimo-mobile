import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/order.dart';
import 'order_labels.dart';

/// The three groups of the kitchen, with the button that ends each.
(String title, String move, Color color) kitchenGroup(AppLocalizations l, OrderStatus s) => switch (s) {
      OrderStatus.confirmed => (l.kitNew, l.kitStart, AppColors.brandBlue),
      OrderStatus.fulfilling => (l.kitCooking, l.kitDone, AppColors.brandTeal),
      _ => (l.kitReady, l.kitHand, AppColors.positive),
    };

/// One order, to be read from a distance.
class KitchenTicket extends StatelessWidget {
  const KitchenTicket(this.order,
      {required this.now, required this.onNext, required this.onUndo, this.move, super.key});
  final CommerceOrder order;
  final DateTime now;

  /// Null: nothing was tapped. True: it can be taken back. False: it is being sent.
  final bool? move;

  /// Null for who may only look.
  final VoidCallback? onNext;
  final VoidCallback onUndo;

  /// "ORD-2026-00012" is "#12" across a kitchen.
  static String shortNumber(String number) {
    final Match? m = RegExp(r'(\d+)$').firstMatch(number);
    return m == null ? number : '#${int.tryParse(m[1]!) ?? m[1]}';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    final (String channel, IconData icon) = orderChannel(l, order.channel);
    final TextStyle food = AppTextStyles.title.copyWith(fontSize: 19);
    final String notes = order.notes?.trim() ?? '';
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          children: <Widget>[
            Text(isolateText(shortNumber(order.orderNumber)), style: AppTextStyles.headline),
            _Waited(now.difference(order.createdAt).inMinutes, order.createdAt),
          ],
        ),
        Row(children: <Widget>[
          Icon(icon, size: 16, color: small?.color),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              <String>[channel, if (order.customerName case final String n) isolateText(n)].join(' · '),
              style: small,
            ),
          ),
        ]),
        const SizedBox(height: AppSpacing.md),
        for (final OrderItem i in order.items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text('${formatNumber(i.quantity)}×', style: food.copyWith(color: AppColors.brandBlue.ink(context))),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(isolateText(i.description), style: food)),
            ]),
          ),
        if (notes.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                Icon(Icons.sticky_note_2_outlined, size: 20, color: AppColors.warning.ink(context)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(isolateText(notes), style: AppTextStyles.title)),
              ]),
            ),
          ),
        ],
        if (onNext != null || move != null) ...<Widget>[const SizedBox(height: AppSpacing.md), _button(context, l)],
      ]),
    );
  }

  Widget _button(BuildContext context, AppLocalizations l) {
    final String label = kitchenGroup(l, order.status).$2;
    final String number = shortNumber(order.orderNumber);
    if (move == null) {
      return Semantics(
        label: '$label $number',
        button: true,
        excludeSemantics: true,
        onTap: onNext,
        child: FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(60),
            backgroundColor: AppColors.brandBlue,
            foregroundColor: Colors.white,
            textStyle: AppTextStyles.title,
          ),
          onPressed: onNext,
          child: Text(label, textAlign: TextAlign.center),
        ),
      );
    }
    // Undo sits at the end, away from where most thumbs tapped: a double tap
    // does not take the step back again.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Row(children: <Widget>[
        Icon(Icons.check_circle_rounded, color: AppColors.positive.ink(context)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(label, style: AppTextStyles.title)),
        if (move!)
          Semantics(
            label: '${l.tasksUndo} $number',
            button: true,
            excludeSemantics: true,
            onTap: onUndo,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(88, 52), textStyle: AppTextStyles.bodyStrong),
              onPressed: onUndo,
              child: Text(l.tasksUndo),
            ),
          )
        else
          const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
      ]),
    );
  }
}

/// A quarter of an hour is late, half an hour is very late.
class _Waited extends StatelessWidget {
  const _Waited(this.minutes, this.since);
  final int minutes;
  final DateTime since;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool late = minutes >= 15;
    final bool veryLate = minutes >= 30;
    final Color ink = veryLate
        ? Colors.white
        : late
            ? AppColors.warning.ink(context)
            : Theme.of(context).textTheme.bodySmall!.color!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: veryLate ? AppColors.lateFill : null,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Padding(
        padding:
            veryLate ? const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs) : EdgeInsets.zero,
        child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
          if (late) ...<Widget>[
            Icon(Icons.schedule_rounded, size: 18, color: ink),
            const SizedBox(width: AppSpacing.xs)
          ],
          Flexible(
            child: Text(
              // A day later the minutes say nothing any more.
              minutes >= 600 ? formatDayMonth(since) : l.kitMinutes(formatNumber(minutes < 0 ? 0 : minutes)),
              style: AppTextStyles.title.copyWith(color: ink),
            ),
          ),
        ]),
      ),
    );
  }
}
