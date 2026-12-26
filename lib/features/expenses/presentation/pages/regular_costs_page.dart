import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/fixed_costs.dart';
import '../cubit/fixed_costs_cubits.dart';
import '../widgets/expense_labels.dart';

String _every(AppLocalizations l, CostFrequency f) => switch (f) {
      CostFrequency.weekly => l.costsWeekly,
      CostFrequency.monthly => l.costsMonthly,
      CostFrequency.quarterly => l.costsQuarterly,
      CostFrequency.yearly => l.costsYearly,
    };

/// Rent and bills set once. Raqimo records each on its day.
class RegularCostsPage extends StatelessWidget {
  const RegularCostsPage({required this.currency, required this.canWrite, super.key});
  final String currency;
  final bool canWrite;

  void _edit(BuildContext context, [RegularCost? cost]) => RqSheet.show<void>(
        context: context,
        title: cost == null ? AppLocalizations.of(context)!.costsAdd : AppLocalizations.of(context)!.costsEdit,
        builder: (_) => _CostForm(cubit: context.read<RegularCostsCubit>(), cost: cost),
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final RegularCostsCubit cubit = context.read<RegularCostsCubit>();
    return Scaffold(
      appBar: RqAppBar(title: l.costsTitle, actions: <Widget>[
        if (canWrite)
          RqIconChip(tooltip: l.costsAdd, onTap: () => _edit(context), child: const Icon(Icons.add_rounded)),
      ]),
      body: RqRefresh(
        onRefresh: () => cubit.load(quiet: true),
        child: BlocBuilder<RegularCostsCubit, FixedState<RegularCosts>>(
          builder: (_, FixedState<RegularCosts> s) => CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              switch (s) {
                FixedState<RegularCosts>(:final Failure failure?) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: RqErrorState(
                        title: l.costsLoadError,
                        message: failureText(l, failure),
                        retryLabel: l.retry,
                        onRetry: cubit.load),
                  ),
                FixedState<RegularCosts>(data: null) => const SliverPadding(
                    padding: AppSpacing.page, sliver: SliverToBoxAdapter(child: RqSkeleton(height: 220, radius: 20))),
                FixedState<RegularCosts>(data: RegularCosts(items: [])) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: RqEmptyState(
                      icon: Icons.event_repeat_outlined,
                      title: l.costsEmpty,
                      message: l.costsEmptyBody,
                      actionLabel: canWrite ? l.costsAdd : null,
                      onAction: canWrite ? () => _edit(context) : null,
                    ),
                  ),
                FixedState<RegularCosts>(:final RegularCosts data?) => SliverPadding(
                    padding: AppSpacing.page,
                    sliver: SliverList.list(children: <Widget>[
                      Text(l.costsAbout(formatMoney(data.monthlyTotal, currencyCode: currency)),
                          style: AppTextStyles.title),
                      const SizedBox(height: AppSpacing.md),
                      RqCard(
                        padding: EdgeInsets.zero,
                        child: Column(children: <Widget>[
                          for (final (int i, RegularCost c) in data.items.indexed) ...<Widget>[
                            if (i > 0) const RqRowDivider(startInset: 68),
                            RqListRow(
                              leading: RqIconTile(
                                  icon: expenseCategoryIcon(c.category),
                                  color:
                                      c.status == CostStatus.active ? AppColors.moneyOut : AppColors.darkTextTertiary),
                              title: isolateText(c.name),
                              subtitle: <String>[
                                _every(l, c.frequency),
                                switch (c.status) {
                                  CostStatus.active => l.costsNext(formatDate(c.next)),
                                  CostStatus.paused => l.costsPaused,
                                  CostStatus.ended => l.costsEnded,
                                },
                              ].join(' · '),
                              trailingText: formatMoney(c.amount, currencyCode: currency),
                              showChevron: canWrite,
                              onTap: canWrite ? () => _edit(context, c) : null,
                            ),
                          ],
                        ]),
                      ),
                    ]),
                  ),
              },
              SliverPadding(padding: EdgeInsets.only(bottom: pageBottomPadding(context))),
            ],
          ),
        ),
      ),
    );
  }
}

class _CostForm extends StatefulWidget {
  const _CostForm({required this.cubit, this.cost});
  final RegularCostsCubit cubit;
  final RegularCost? cost;

  @override
  State<_CostForm> createState() => _CostFormState();
}

class _CostFormState extends State<_CostForm> {
  late final RegularCost? _cost = widget.cost;
  late final TextEditingController _name = TextEditingController(text: _cost?.name);
  late final TextEditingController _amount = TextEditingController(text: _cost?.amount.toStringAsFixed(2));
  late String _category = _cost?.category ?? 'Rent';
  late CostFrequency _frequency = _cost?.frequency ?? CostFrequency.monthly;
  late DateTime _start = _cost?.start ?? DateUtils.dateOnly(DateTime.now());
  late int _remind = _cost?.remindDays ?? 3;
  bool _busy = false;
  Failure? _failure;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  /// Once a payment is recorded the server keeps the dates fixed.
  bool get _started => (_cost?.recorded ?? 0) > 0;

  Future<void> _run(Future<Failure?> Function() job) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    final Failure? f = await job();
    if (!mounted) return;
    if (f == null) return Navigator.of(context).pop();
    setState(() {
      _busy = false;
      _failure = f;
    });
  }

  Future<void> _delete(AppLocalizations l) async {
    final bool yes = await RqDialog.confirm(
          context: context,
          title: l.costsDeleteAsk(isolateText(_cost!.name)),
          message: l.costsDeleteBody,
          confirmLabel: l.delete,
          cancelLabel: l.cancel,
          destructive: true,
        ) ??
        false;
    if (yes && mounted) await _run(() => widget.cubit.delete(_cost.id));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final RegularCost? cost = _cost;
    final bool ended = cost?.status == CostStatus.ended;
    final bool ready = _name.text.trim().isNotEmpty && (numberOf(_amount) ?? 0) > 0;
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: <Widget>[
      if (!ended) ...<Widget>[
        RqField(controller: _name, label: l.costsName, onChanged: (_) => setState(() {})),
        gap,
        RqField(
          controller: _amount,
          label: l.amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: numberInput(),
          onChanged: (_) => setState(() {}),
        ),
        if (_started) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(l.costsAmountHint, style: AppTextStyles.caption)
        ],
        gap,
        RqSelect<String>(
          label: l.category,
          sheetTitle: l.category,
          value: _category,
          options: <RqSelectOption<String>>[
            // Salaries have a page of their own.
            for (final String c in <String>{...kExpenseCategories.where((String c) => c != 'Salaries'), _category})
              RqSelectOption<String>(value: c, label: expenseCategoryLabel(l, c)),
          ],
          onChanged: (String v) => setState(() => _category = v),
        ),
        gap,
        if (!_started) ...<Widget>[
          RqSelect<CostFrequency>(
            label: l.costsHow,
            sheetTitle: l.costsHow,
            value: _frequency,
            options: <RqSelectOption<CostFrequency>>[
              for (final CostFrequency f in CostFrequency.values)
                RqSelectOption<CostFrequency>(value: f, label: _every(l, f)),
            ],
            onChanged: (CostFrequency v) => setState(() => _frequency = v),
          ),
          gap,
          RqDatePicker(
            label: l.costsFirst,
            valueLabel: formatDate(_start),
            initialDate: _start,
            // The server goes back one year at most.
            firstDate: DateTime(today.year - 1, today.month, today.day + 1),
            lastDate: DateTime(today.year + 5),
            doneLabel: l.done,
            onChanged: (DateTime d) => setState(() => _start = d),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(l.costsFirstHint, style: AppTextStyles.caption),
          gap,
        ],
        RqSelect<int>(
          label: l.costsRemind,
          sheetTitle: l.costsRemind,
          value: _remind,
          options: <RqSelectOption<int>>[
            for (final int d in <int>{0, 1, 3, 7, _remind})
              RqSelectOption<int>(
                value: d,
                label: switch (d) {
                  0 => l.costsRemindNone,
                  1 => l.costsRemind1,
                  3 => l.costsRemind3,
                  7 => l.costsRemind7,
                  _ => formatNumber(d),
                },
              ),
          ],
          onChanged: (int v) => setState(() => _remind = v),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
      if (_failure != null) RqInlineError(failureText(l, _failure!)),
      if (!ended)
        RqButton.primary(
          label: l.save,
          loading: _busy,
          onPressed: ready && !_busy
              ? () => _run(() => widget.cubit.save(
                    RegularCostDraft(
                      name: _name.text.trim(),
                      category: _category,
                      amount: numberOf(_amount)!,
                      remindDays: _remind,
                      frequency: _started ? null : _frequency,
                      start: _started ? null : _start,
                    ),
                    id: cost?.id,
                  ))
              : null,
        ),
      if (cost != null) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        Row(children: <Widget>[
          if (!ended) ...<Widget>[
            Expanded(
              child: RqButton.secondary(
                label: cost.status == CostStatus.active ? l.costsPause : l.costsResume,
                onPressed: _busy
                    ? null
                    : () => _run(() => widget.cubit.pause(cost.id, paused: cost.status == CostStatus.active)),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(child: RqButton.danger(label: l.delete, onPressed: _busy ? null : () => _delete(l))),
        ]),
      ],
    ]);
  }
}
