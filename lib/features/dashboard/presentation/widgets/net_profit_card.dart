import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../domain/entities/dashboard_summary.dart';

/// The hero card at the top of the Dashboard: net profit + trend sparkline.
/// Keep this visually unambiguous — it's the single number a business
/// owner checks first (see Atlas's financial-UX guidance).
class NetProfitCard extends StatelessWidget {
  const NetProfitCard({required this.summary, super.key});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final bool isUp = summary.netProfitChangePct >= 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Net Profit', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Text(
              formatMoney(summary.netProfit, currencyCode: summary.currencyCode),
              style: Theme.of(context).textTheme.displayLarge,
            ),
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                Icon(
                  isUp ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 16,
                  color: isUp ? AppColors.positive : AppColors.negative,
                ),
                const SizedBox(width: 4),
                Text(
                  '${formatChangePct(summary.netProfitChangePct)} vs last month',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isUp ? AppColors.positive : AppColors.negative,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
