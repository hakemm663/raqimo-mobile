import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/budget.dart';
import '../../domain/entities/expense.dart';
import '../cubit/budget_cubits.dart';
import 'expense_labels.dart';

/// What stays of the budget after the expense being written, before it is saved.
class BudgetHint extends StatelessWidget {
  const BudgetHint({required this.category, required this.amount, this.editing, super.key});
  final String? category;
  final double amount;
  final Expense? editing;

  @override
  Widget build(BuildContext context) => BlocBuilder<BudgetHintCubit, MonthBudgets?>(
        builder: (BuildContext context, MonthBudgets? month) {
          final List<BudgetLeft> rows = month == null
              ? const <BudgetLeft>[]
              : budgetsAfter(month, category: category, amount: amount, editing: editing);
          return Semantics(
            liveRegion: true,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
              for (final BudgetLeft r in rows) _Row(r, currency: month!.currency),
            ]),
          );
        },
      );
}

class _Row extends StatelessWidget {
  const _Row(this.row, {required this.currency});
  final BudgetLeft row;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String name = budgetName(l, row.budget.category);
    final String money = formatMoney(row.left.abs(), currencyCode: currency);
    final bool fine = row.level == BudgetLeftLevel.fine;
    final Color color = (fine ? AppColors.positive : AppColors.warning).ink(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Icon(fine ? Icons.savings_outlined : Icons.warning_amber_rounded, size: 18, color: color),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            switch (row.level) {
              BudgetLeftLevel.over => l.budgetAfterOver(name, money),
              BudgetLeftLevel.near => l.budgetAfterNear(name, money),
              BudgetLeftLevel.fine => l.budgetAfterFine(name, money),
            },
            style: (fine ? AppTextStyles.caption : AppTextStyles.bodyStrong).copyWith(color: color),
          ),
        ),
      ]),
    );
  }
}

/// "Rent", or all spending together.
String budgetName(AppLocalizations l, String? category) =>
    category == null ? l.budgetAll : expenseCategoryLabel(l, category);
