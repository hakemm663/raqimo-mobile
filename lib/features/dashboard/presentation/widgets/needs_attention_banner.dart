import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';

/// "Needs your attention" banner — surfaces overdue/outstanding invoices
/// so the business owner doesn't have to go looking for them.
class NeedsAttentionBanner extends StatelessWidget {
  const NeedsAttentionBanner({
    required this.outstandingAmount,
    required this.invoiceCount,
    required this.currencyCode,
    this.onTap,
    super.key,
  });

  final double outstandingAmount;
  final int invoiceCount;
  final String currencyCode;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (invoiceCount <= 0) {
      return const SizedBox.shrink();
    }
    return Card(
      color: AppColors.warning.withValues(alpha: 0.1),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              const Icon(Icons.notifications_active_outlined, color: AppColors.warning),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${formatMoney(outstandingAmount, currencyCode: currencyCode)} is overdue',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    Text(
                      'From $invoiceCount ${invoiceCount == 1 ? 'invoice' : 'invoices'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
