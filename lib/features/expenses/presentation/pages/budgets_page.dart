import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/budget.dart';
import '../cubit/budget_cubits.dart';
import '../widgets/budget_form.dart';
import '../widgets/budget_hint.dart';
import '../widgets/expense_labels.dart';

/// The owner sets a limit per month and sees at once which one is running out.
class BudgetsPage extends StatelessWidget {
  const BudgetsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<BudgetsCubit>(
        create: (_) => getIt<BudgetsCubit>()..load(),
        child: const BudgetsView(),
      );
}

@visibleForTesting
class BudgetsView extends StatelessWidget {
  const BudgetsView({super.key});

  void _edit(BuildContext context, BudgetsData d, {Budget? budget, String? category}) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    RqSheet.show<void>(
      context: context,
      title: budget == null ? l.budgetAdd : budgetName(l, budget.category),
      builder: (_) => BudgetForm(
        cubit: context.read<BudgetsCubit>(),
        budget: budget,
        category: category,
        taken: <String?>{for (final Budget b in d.month.budgets) b.category},
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.budgetsTitle),
      body: LoadBody<BudgetsCubit, BudgetsData>(
        errorTitle: l.budgetsLoadError,
        slivers: (BudgetsData d) {
          final MonthBudgets m = d.month;
          return <Widget>[
            if (m.budgets.isEmpty)
              pageBox(RqEmptyState(
                icon: Icons.savings_outlined,
                title: l.budgetsEmptyTitle,
                message: l.budgetsEmptyBody,
              ))
            else ...<Widget>[
              pageBox(Text(formatMonth(m.month), style: AppTextStyles.title)),
              for (final Budget b in m.budgets)
                pageBox(_BudgetCard(b,
                    currency: m.currency, onTap: d.canWrite ? () => _edit(context, d, budget: b) : null)),
            ],
            if (d.canWrite)
              pageBox(
                RqButton.primary(label: l.budgetAdd, icon: Icons.add_rounded, onPressed: () => _edit(context, d)),
                top: AppSpacing.lg,
              ),
            if (m.unbudgeted.isNotEmpty)
              pageBox(
                RqGroup(title: l.budgetsWithout, hint: l.budgetsWithoutHint, children: <Widget>[
                  for (final ({String category, double spent}) u in m.unbudgeted)
                    RqListRow(
                      leading: RqIconTile(icon: expenseCategoryIcon(_known(u.category)), color: AppColors.moneyOut),
                      title: expenseCategoryLabel(l, _known(u.category)),
                      trailingText: formatMoney(u.spent, currencyCode: m.currency),
                      showChevron: d.canWrite,
                      onTap: d.canWrite ? () => _edit(context, d, category: _known(u.category)) : null,
                    ),
                ]),
                top: AppSpacing.xl,
              ),
          ];
        },
      ),
    );
  }

  /// The server sends these in small letters.
  static String _known(String category) =>
      budgetCategories.firstWhere((String c) => c.toLowerCase() == category.toLowerCase(), orElse: () => category);
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard(this.budget, {required this.currency, this.onTap});
  final Budget budget;
  final String currency;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final TextStyle? soft = Theme.of(context).textTheme.bodySmall;
    String money(double v) => formatMoney(v, currencyCode: currency);
    final bool calm = !budget.active || budget.status == BudgetStatus.ok;
    final Color color = !budget.active
        ? (dark ? AppColors.darkTextTertiary : AppColors.lightTextSecondary)
        : calm
            ? AppColors.positive
            : AppColors.warning;
    return RqCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Wrap(alignment: WrapAlignment.spaceBetween, spacing: AppSpacing.md, children: <Widget>[
          Text(budgetName(l, budget.category), style: AppTextStyles.bodyStrong),
          Text(
            !budget.active
                ? l.budgetOff
                : budget.remaining < 0
                    ? l.budgetOver(money(-budget.remaining))
                    : l.budgetLeft(money(budget.remaining)),
            style: AppTextStyles.bodyStrong.copyWith(color: color.ink(context)),
          ),
        ]),
        const SizedBox(height: AppSpacing.md),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: (budget.spent / budget.amount).clamp(0, 1),
            minHeight: 8,
            backgroundColor: dark ? AppColors.darkBorder : AppColors.lightBorder,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l.budgetSpentOf(money(budget.spent), money(budget.amount)), style: soft),
        if (budget.active && budget.status == BudgetStatus.onTrackToExceed)
          Text(l.budgetPace(money(budget.forecast)), style: soft?.copyWith(color: AppColors.warning.ink(context))),
      ]),
    );
  }
}
