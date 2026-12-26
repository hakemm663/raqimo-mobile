import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../expenses/presentation/widgets/expense_labels.dart';
import '../../domain/cost_groups.dart';
import '../../domain/entities/report_summary.dart';
import '../cubit/reports_state.dart' show CardData;
import 'report_card.dart';

/// The four biggest kinds of cost, and the rest together.
class ReportCostsCard extends StatelessWidget {
  const ReportCostsCard({required this.expensesResult, required this.currencyCode, required this.onRetry, super.key});
  final CardData<List<ExpenseByCategory>> expensesResult;
  final String currencyCode;
  final VoidCallback onRetry;

  static const List<Color> _colors = <Color>[
    AppColors.moneyOut,
    AppColors.brandBlue,
    AppColors.brandTeal,
    AppColors.positive,
    AppColors.lightTextSecondary,
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return ReportCard<List<ExpenseByCategory>>(
      title: l.reportsWhereMoneyGoes,
      icon: Icons.pie_chart_outline_rounded,
      color: AppColors.moneyOut,
      result: expensesResult,
      empty: l.reportsNoCostsYet,
      onRetry: onRetry,
      body: (List<ExpenseByCategory> data) {
        final List<GroupedExpense> groups =
            groupExpenses(data, otherLabel: l.reportsOther).where((GroupedExpense g) => g.amount > 0).toList();
        return groups.isEmpty
            ? null
            : RqDonut(
                totalLabel: l.reportsCostsLabel,
                format: (double v) => formatMoney(v, currencyCode: currencyCode),
                shares: <RqShare>[
                  for (int i = 0; i < groups.length; i++)
                    (
                      label: groups[i].isOther ? groups[i].category : expenseCategoryLabel(l, groups[i].category),
                      value: groups[i].amount,
                      color: _colors[i],
                    ),
                ],
              );
      },
    );
  }
}
