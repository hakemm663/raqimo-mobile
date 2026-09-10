import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// One of the four small stat tiles (Revenue, Collected, Expenses,
/// Outstanding) laid out 2x2 under the Net Profit hero card.
class StatCard extends StatelessWidget {
  const StatCard({
    required this.label,
    required this.value,
    this.changeLabel,
    this.isPositiveChange,
    super.key,
  });

  final String label;
  final String value;
  final String? changeLabel;
  final bool? isPositiveChange;

  @override
  Widget build(BuildContext context) {
    final Color? changeColor = isPositiveChange == null
        ? null
        : (isPositiveChange! ? AppColors.positive : AppColors.negative);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Text(value, style: Theme.of(context).textTheme.titleMedium),
            if (changeLabel != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                changeLabel!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: changeColor),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
