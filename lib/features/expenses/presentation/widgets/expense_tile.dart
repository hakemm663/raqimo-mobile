import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../domain/entities/expense.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense, this.onDelete});
  final Expense expense;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.negative.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(_iconFor(expense.category), size: 20, color: AppColors.negative),
      ),
      title: Text(expense.description, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${expense.category ?? 'Other'} · ${DateFormat('MMM d').format(expense.date)}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: Text(
        formatMoney(expense.amount, currencyCode: expense.currencyCode),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.negative,
        ),
      ),
      onLongPress: onDelete != null ? () => _confirmDelete(context) : null,
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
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
