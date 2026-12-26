import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/order.dart';
import 'order_labels.dart';

/// The order's road to the customer in four parts: confirmed, preparing, ready
/// (or on the way), delivered. Nothing for a draft or a cancelled order.
class OrderProgress extends StatelessWidget {
  const OrderProgress({required this.status, super.key});
  final OrderStatus status;

  static int _step(OrderStatus s) => switch (s) {
        OrderStatus.confirmed => 1,
        OrderStatus.fulfilling => 2,
        OrderStatus.ready || OrderStatus.dispatched => 3,
        OrderStatus.delivered => 4,
        OrderStatus.draft || OrderStatus.cancelled => 0,
      };

  @override
  Widget build(BuildContext context) {
    final int step = _step(status);
    if (step == 0) return const SizedBox.shrink();
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color on = step == 4 ? AppColors.positive : AppColors.brandBlue;
    final Color off = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    return Semantics(
      label: l.ordersStep(formatNumber(step), orderStatusLabel(l, status)),
      child: Row(children: <Widget>[
        for (int i = 1; i <= 4; i++) ...<Widget>[
          if (i > 1) const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: AnimatedContainer(
              duration: RqMotion.of(context, RqMotion.capsule),
              height: 4,
              decoration: BoxDecoration(color: i <= step ? on : off, borderRadius: BorderRadius.circular(2)),
            ),
          ),
        ],
      ]),
    );
  }
}
