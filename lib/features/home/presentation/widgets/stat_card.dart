import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/animated_count_text.dart';

/// One of the four small stat tiles (Revenue, Collected, Expenses,
/// Outstanding) laid out 2x2 under the Net Profit hero card. Each tile
/// carries a coloured icon chip and a directional trend chip whose arrow
/// follows the actual change and whose colour follows whether that change
/// is *good* for this metric (revenue up = good, expenses up = bad).
class StatCard extends StatelessWidget {
  const StatCard({
    required this.label,
    required this.amount,
    this.currencyCode = 'EGP',
    this.changePct,
    this.higherIsBetter = true,
    this.changeLabel,
    this.accent,
    this.icon,
    super.key,
  });

  final String label;
  final double amount;
  final String currencyCode;

  /// Period-over-period change. When provided, renders a signed, arrowed,
  /// good/bad-coloured chip. Mutually exclusive with [changeLabel].
  final double? changePct;
  final bool higherIsBetter;

  /// A plain, uncoloured caption (e.g. "3 invoices") when there's no pct.
  final String? changeLabel;

  final Color? accent;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Color accentColor = accent ?? AppColors.brand;

    // Announce the tile as one node: its meaning label plus the resolved
    // amount, so a screen reader reads "Money you billed, EGP 48,370" instead
    // of the animating count digits.
    final String semanticLabel =
        '$label, ${formatMoney(amount, currencyCode: currencyCode)}';

    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Row(
                children: <Widget>[
                  if (icon != null)
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(icon, size: 15, color: accentColor),
                    ),
                  if (icon != null) const SizedBox(width: 8),
                  Expanded(
                    child: Text(label,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // At extreme Dynamic Type / large Android font scales the amount
              // would otherwise overflow the tile; scale it down to fit its
              // width, left-aligned (RTL-aware) so tiles never clip.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: AnimatedCountText.money(
                  amount,
                  currencyCode: currencyCode,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 4),
              if (changePct != null)
                _TrendChip(
                    changePct: changePct!, higherIsBetter: higherIsBetter)
              else if (changeLabel != null)
                Text(changeLabel!,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}

/// A compact "▲ 12.4%" / "▼ 3.1%" chip. Arrow = direction of change;
/// colour = whether that direction is good for the metric. Zero is neutral.
class _TrendChip extends StatelessWidget {
  const _TrendChip({required this.changePct, required this.higherIsBetter});
  final double changePct;
  final bool higherIsBetter;

  @override
  Widget build(BuildContext context) {
    final bool flat = changePct.abs() < 0.05;
    final bool up = changePct > 0;
    final bool good = flat
        ? true
        : (up == higherIsBetter); // up&higherIsBetter, or down&lowerIsBetter
    final Color color = flat
        ? (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)
        : (good ? AppColors.positive : AppColors.negative);
    final IconData arrow = flat
        ? Icons.remove
        : (up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(arrow, size: 13, color: color),
        const SizedBox(width: 2),
        Text(
          '${changePct.abs().toStringAsFixed(1)}%',
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
