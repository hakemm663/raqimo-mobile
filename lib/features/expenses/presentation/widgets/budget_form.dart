import 'package:flutter/material.dart';

import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/budget.dart';
import '../../domain/entities/expense.dart';
import '../cubit/budget_cubits.dart';
import 'budget_hint.dart';

const List<String> budgetCategories = kExpenseCategories;

/// The limit, when to warn, and whether it is on. Closes once the server has it.
class BudgetForm extends StatefulWidget {
  const BudgetForm({required this.cubit, required this.taken, this.budget, this.category, super.key});
  final BudgetsCubit cubit;
  final Budget? budget;

  /// Chosen already when the form opens from a category's own row.
  final String? category;

  /// Each category has one budget.
  final Set<String?> taken;

  @override
  State<BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends State<BudgetForm> {
  /// Stands for all spending in the list; the server wants no category then.
  static const String _all = '*';

  late final TextEditingController _amount = TextEditingController(text: widget.budget?.amount.toStringAsFixed(2));
  late final List<String> _free = <String>[
    if (!widget.taken.contains(null)) _all,
    for (final String c in <String>{...budgetCategories, if (widget.category != null) widget.category!})
      if (!widget.taken.any((String? t) => t?.toLowerCase() == c.toLowerCase())) c,
  ];
  late String? _category = widget.category ?? (_free.contains(_all) ? _all : null);
  late int _alert = widget.budget?.alertPercent ?? 80;
  late bool _active = widget.budget?.active ?? true;
  bool _busy = false;
  Failure? _failure;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _run(Future<Failure?> job) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    final Failure? f = await job;
    if (!mounted) return;
    if (f == null) return Navigator.of(context).pop();
    setState(() {
      _busy = false;
      _failure = f;
    });
  }

  Future<void> _delete(AppLocalizations l) async {
    final bool? yes = await RqDialog.confirm(
      context: context,
      title: l.budgetDelete,
      message: l.budgetDeleteBody,
      confirmLabel: l.delete,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (yes == true && mounted) await _run(widget.cubit.remove(widget.budget!.id));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Budget? budget = widget.budget;
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    final double amount = numberOf(_amount) ?? 0;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      if (budget == null) ...<Widget>[
        RqSelect<String>(
          label: l.budgetFor,
          sheetTitle: l.budgetFor,
          hint: l.selectCategory,
          value: _category,
          options: <RqSelectOption<String>>[
            for (final String c in _free) RqSelectOption<String>(value: c, label: budgetName(l, c == _all ? null : c)),
          ],
          onChanged: (String v) => setState(() => _category = v),
        ),
        gap,
      ],
      RqField(
        controller: _amount,
        label: l.budgetAmount,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: numberInput(),
        onChanged: (_) => setState(() {}),
      ),
      gap,
      RqSelect<int>(
        label: l.budgetWarnAt,
        sheetTitle: l.budgetWarnAt,
        value: _alert,
        options: <RqSelectOption<int>>[
          for (final int p in <int>{50, 70, 80, 90, 100, _alert}.toList()..sort())
            RqSelectOption<int>(value: p, label: l.budgetWarnUsed(formatPercent(p))),
        ],
        onChanged: (int v) => setState(() => _alert = v),
      ),
      if (budget != null) ...<Widget>[
        gap,
        MergeSemantics(
          child: Row(children: <Widget>[
            Expanded(child: Text(l.budgetOn, style: AppTextStyles.body)),
            Switch.adaptive(
              value: _active,
              activeTrackColor: AppColors.positive,
              onChanged: _busy ? null : (bool v) => setState(() => _active = v),
            ),
          ]),
        ),
      ],
      const SizedBox(height: AppSpacing.lg),
      if (_failure case final Failure f) RqInlineError(failureText(l, f)),
      RqButton.primary(
        label: l.save,
        loading: _busy,
        onPressed: _busy || amount <= 0 || (budget == null && _category == null)
            ? null
            : () => _run(widget.cubit.save(
                  (
                    category: _category == _all ? null : _category,
                    amount: amount,
                    alertPercent: _alert,
                    active: _active,
                  ),
                  id: budget?.id,
                )),
      ),
      if (budget != null) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        RqButton.danger(label: l.delete, onPressed: _busy ? null : () => _delete(l)),
      ],
    ]);
  }
}
