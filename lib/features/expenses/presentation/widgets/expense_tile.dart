import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/pressable_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/expense.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense, this.onDelete, this.onOpenReceipt});
  final Expense expense;
  final VoidCallback? onDelete;

  /// Shown only when a receipt is actually stored for this expense.
  final VoidCallback? onOpenReceipt;

  @override
  Widget build(BuildContext context) {
    return PressableCard(
      onLongPress: onDelete != null ? () => _confirmDelete(context) : null,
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
                        '${_localizedCategory(context, expense.category)} · ${DateFormat('MMM d').format(expense.spentAt)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (expense.hasReceipt && onOpenReceipt != null)
                  IconButton(
                    icon: const Icon(Icons.receipt_long_outlined, size: 20),
                    tooltip: AppLocalizations.of(context)!.receiptTooltip,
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
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog.adaptive(
        title: Text(l.deleteExpenseTitle),
        content: Text(l.deleteExpenseBody(expense.description)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.cancel)),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.negative),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok == true) onDelete?.call();
  }

  String _localizedCategory(BuildContext context, String? category) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return switch (category) {
      'Office & Supplies' => l.expenseCatOfficeSupplies,
      'Salaries & Payroll' => l.expenseCatSalariesPayroll,
      'Marketing & Ads' => l.expenseCatMarketingAds,
      'Software & Subscriptions' => l.expenseCatSoftwareSubscriptions,
      'Travel & Transportation' => l.expenseCatTravelTransportation,
      'Utilities & Bills' => l.expenseCatUtilitiesBills,
      'Equipment' => l.expenseCatEquipment,
      'Rent' => l.expenseCatRent,
      'Legal & Professional' => l.expenseCatLegalProfessional,
      _ => l.expenseCatOther,
    };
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
