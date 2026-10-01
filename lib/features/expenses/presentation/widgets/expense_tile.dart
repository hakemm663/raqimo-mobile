import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../domain/entities/expense.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense, this.onDelete, this.onOpenReceipt});
  final Expense expense;
  final VoidCallback? onDelete;

  /// Shown only when a receipt is actually stored for this expense.
  final VoidCallback? onOpenReceipt;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onLongPress: onDelete != null ? () => _confirmDelete(context) : null,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.negative.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_iconFor(expense.category),
                      size: 20, color: AppColors.negative),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(expense.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(
                        '${expense.category ?? 'Other'} · ${DateFormat('MMM d').format(expense.spentAt)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (expense.hasReceipt && onOpenReceipt != null)
                  IconButton(
                    icon: const Icon(Icons.receipt_long_outlined, size: 20),
                    tooltip: 'Receipt',
                    onPressed: onOpenReceipt,
                  ),
                const SizedBox(width: 8),
                Text(
                  formatMoney(expense.amount, currencyCode: expense.currency),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.negative,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog.adaptive(
        title: const Text('Delete expense?'),
        content: Text('Remove "${expense.description}" permanently?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.negative),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) onDelete?.call();
  }

  IconData _iconFor(String? category) => switch (category) {
        'Office & Supplies' => Icons.inventory_2_outlined,
        'Salaries & Payroll' => Icons.people_outline,
        'Marketing & Ads' => Icons.campaign_outlined,
        'Software & Subscriptions' => Icons.computer_outlined,
        'Travel & Transportation' => Icons.directions_car_outlined,
        'Utilities & Bills' => Icons.bolt_outlined,
        'Equipment' => Icons.build_outlined,
        'Rent' => Icons.home_outlined,
        'Legal & Professional' => Icons.gavel_outlined,
        _ => Icons.receipt_outlined,
      };
}
