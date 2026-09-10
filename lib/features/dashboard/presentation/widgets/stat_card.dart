import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_count_text.dart';

/// One of the four small stat tiles (Revenue, Collected, Expenses,
/// Outstanding) laid out 2x2 under the Net Profit hero card. Each tile
/// carries a coloured icon chip to make the metric scannable at a glance,
/// and its amount counts up so refreshes feel live.
class StatCard extends StatelessWidget {
  const StatCard({
    required this.label,
    required this.amount,
    this.currencyCode = 'EGP',
    this.changeLabel,
    this.isPositiveChange,
    this.accent,
    this.icon,
    super.key,
  });

  final String label;
  final double amount;
  final String currencyCode;
  final String? changeLabel;
  final bool? isPositiveChange;
  final Color? accent;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Color? changeColor = isPositiveChange == null
        ? null
        : (isPositiveChange! ? AppColors.positive : AppColors.negative);
    final Color accentColor = accent ?? AppColors.brand;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Spacer(),
            AnimatedCountText.money(
              amount,
              currencyCode: currencyCode,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (changeLabel != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                changeLabel!,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: changeColor, fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
