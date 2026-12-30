import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';

/// Red is for deleting everywhere else. In the accounts the owner asked for it
/// on money that went out and on a loss, always together with a minus.
Color? accountsRed(BuildContext context, double amount) => amount < 0 ? AppColors.negative.ink(context) : null;

/// A name and its amount. The amount is never cut: it shrinks, and at large
/// text it goes under the name.
class AmountRow extends StatelessWidget {
  const AmountRow({
    required this.name,
    required this.amount,
    this.hint,
    this.amountHint,
    this.color,
    this.strong = false,
    this.onTap,
    super.key,
  });
  final String name;
  final String amount;
  final String? hint;
  final String? amountHint;
  final Color? color;
  final bool strong;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool stacked = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    final TextStyle? soft = Theme.of(context).textTheme.bodySmall;
    final TextStyle style = strong ? AppTextStyles.bodyStrong : AppTextStyles.body;
    final Widget left = Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Text(name, style: style, maxLines: 3, overflow: TextOverflow.ellipsis),
      if (hint != null) Text(hint!, style: soft),
    ]);
    final Widget right =
        Column(crossAxisAlignment: stacked ? CrossAxisAlignment.start : CrossAxisAlignment.end, children: <Widget>[
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(amount, maxLines: 1, style: style.copyWith(color: color, fontWeight: FontWeight.w600)),
      ),
      if (amountHint != null) FittedBox(fit: BoxFit.scaleDown, child: Text(amountHint!, maxLines: 1, style: soft)),
    ]);
    return Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            child: Row(children: <Widget>[
              Expanded(
                child: stacked
                    ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[left, right])
                    : Row(children: <Widget>[
                        Expanded(flex: 5, child: left),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(flex: 5, child: right),
                      ]),
              ),
              if (onTap != null) Icon(Icons.chevron_right_rounded, size: 20, color: soft?.color),
            ]),
          ),
        ),
      ),
    );
  }
}

/// One line of good or bad news with its sign.
class AccountsNote extends StatelessWidget {
  const AccountsNote(this.text, {required this.good, super.key});
  final String text;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final Color color = good ? AppColors.positive : AppColors.warning;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Icon(good ? Icons.check_circle_outline_rounded : Icons.error_outline_rounded, size: 20, color: color),
      const SizedBox(width: AppSpacing.sm),
      Expanded(child: Text(text, style: AppTextStyles.body.copyWith(color: good ? null : color.ink(context)))),
    ]);
  }
}

/// Full width or a slim column: a list of rows in one card.
class RowsCard extends StatelessWidget {
  const RowsCard(this.rows, {super.key});
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => RqCard(
        padding: EdgeInsets.zero,
        child: Column(children: <Widget>[
          for (int i = 0; i < rows.length; i++) ...<Widget>[
            if (i > 0) const RqRowDivider(startInset: AppSpacing.lg),
            rows[i],
          ],
        ]),
      );
}
