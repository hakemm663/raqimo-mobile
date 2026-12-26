import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/stock.dart';

String stockReasonLabel(AppLocalizations l, StockReason r) => switch (r) {
      StockReason.purchase => l.stockReasonPurchase,
      StockReason.sale || StockReason.orderReserve => l.stockReasonSale,
      StockReason.orderRelease => l.stockReasonCancelled,
      StockReason.customerReturn => l.stockReasonReturn,
      StockReason.adjustment => l.stockReasonAdjust,
    };

IconData _icon(StockReason r) => switch (r) {
      StockReason.purchase => Icons.move_to_inbox_outlined,
      StockReason.sale || StockReason.orderReserve => Icons.shopping_bag_outlined,
      StockReason.orderRelease => Icons.undo_rounded,
      StockReason.customerReturn => Icons.assignment_return_outlined,
      StockReason.adjustment => Icons.rule_rounded,
    };

/// One stock change: why, when, by whom, how many. Opens its order.
class StockMovementRow extends StatelessWidget {
  const StockMovementRow(this.movement, {this.by, this.showProduct = true, super.key});
  final StockMovement movement;

  /// The person's name, when it is known.
  final String? by;

  /// False on the product's own page, where the name is already the title.
  final bool showProduct;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final StockMovement m = movement;
    final bool isIn = m.change > 0;
    final Color color = isIn ? AppColors.brandBlue : AppColors.warning;
    final String reason = stockReasonLabel(l, m.reason);
    final String when = showProduct ? formatTime(m.at) : formatDayMonth(m.at);
    final String note = m.note?.trim() ?? '';
    return RqListRow(
      leading: RqIconTile(icon: _icon(m.reason), color: color),
      title: showProduct ? isolateText(m.productName) : reason,
      subtitle: <String>[
        if (showProduct) reason,
        when,
        if (by != null) l.stockBy(isolateText(by!)),
        if (note.isNotEmpty) isolateText(note),
      ].join(' · '),
      trailing: Text(
        // Kept left to right, so the sign stays before the number in Arabic.
        '\u2066${isIn ? '+' : '−'}${formatNumber(m.change.abs())}\u2069',
        style: AppTextStyles.bodyStrong.copyWith(color: color.ink(context)),
      ),
      showChevron: false,
      onTap: m.orderId == null ? null : () => context.push('/orders/${m.orderId}'),
    );
  }
}
