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
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/fixed_costs.dart';
import '../cubit/fixed_costs_cubits.dart';

/// Who was paid this month and who was not. Managers only.
class SalariesPage extends StatelessWidget {
  const SalariesPage({required this.currency, super.key});
  final String currency;

  Future<void> _pay(BuildContext context, List<PayrollLine> due) async {
    final SalariesCubit cubit = context.read<SalariesCubit>();
    final bool? saved = await Navigator.of(context, rootNavigator: true).push<bool>(
        MaterialPageRoute<bool>(builder: (_) => PaySalariesPage(cubit: cubit, people: due, currency: currency)));
    if (saved == true && context.mounted) AppSnackbar.success(context, AppLocalizations.of(context)!.salSaved);
  }

  Future<void> _undo(BuildContext context, MonthPayroll p) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final SalariesCubit cubit = context.read<SalariesCubit>();
    final bool yes = await RqDialog.confirm(
          context: context,
          title: l.salUndoAsk(formatMonth(cubit.month)),
          message: l.salUndoBody(formatMoney(p.paidTotal, currencyCode: currency)),
          confirmLabel: l.salUndo,
          cancelLabel: l.cancel,
          destructive: true,
        ) ??
        false;
    if (!yes) return;
    final Failure? f = await cubit.undo();
    if (f != null && context.mounted) AppSnackbar.error(context, failureText(l, f));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final SalariesCubit cubit = context.read<SalariesCubit>();
    return Scaffold(
      appBar: RqAppBar(title: l.salTitle),
      body: RqRefresh(
        onRefresh: () => cubit.load(quiet: true),
        child: BlocBuilder<SalariesCubit, FixedState<MonthPayroll>>(
          builder: (_, FixedState<MonthPayroll> s) => CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                sliver: SliverToBoxAdapter(
                  child: Row(children: <Widget>[
                    RqIconChip(
                      tooltip: l.salPrevious,
                      onTap: () => cubit.show(DateTime(cubit.month.year, cubit.month.month - 1)),
                      child: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                        child: Text(formatMonth(cubit.month), textAlign: TextAlign.center, style: AppTextStyles.title)),
                    Visibility.maintain(
                      visible: !cubit.isThisMonth,
                      child: RqIconChip(
                        tooltip: l.salNextMonth,
                        onTap: cubit.isThisMonth
                            ? null
                            : () => cubit.show(DateTime(cubit.month.year, cubit.month.month + 1)),
                        child: const Icon(Icons.chevron_right_rounded),
                      ),
                    ),
                  ]),
                ),
              ),
              switch (s) {
                FixedState<MonthPayroll>(:final Failure failure?) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: RqErrorState(
                        title: l.salLoadError,
                        message: failureText(l, failure),
                        retryLabel: l.retry,
                        onRetry: cubit.load),
                  ),
                FixedState<MonthPayroll>(data: null) => const SliverPadding(
                    padding: AppSpacing.page, sliver: SliverToBoxAdapter(child: RqSkeleton(height: 260, radius: 20))),
                FixedState<MonthPayroll>(data: MonthPayroll(people: [])) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: RqEmptyState(icon: Icons.group_outlined, title: l.salEmpty, message: l.salEmptyBody),
                  ),
                FixedState<MonthPayroll>(:final MonthPayroll data?) => _month(context, l, data),
              },
              SliverPadding(padding: EdgeInsets.only(bottom: pageBottomPadding(context))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _month(BuildContext context, AppLocalizations l, MonthPayroll p) {
    final List<PayrollLine> due = p.due, paid = p.paid;
    Widget total(String label, double amount, int people, Color color) => Expanded(
          child: MergeSemantics(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(label, style: AppTextStyles.caption),
              const SizedBox(height: AppSpacing.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(formatMoney(amount, currencyCode: currency),
                    style: AppTextStyles.title.copyWith(color: color.ink(context))),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(l.salPeople(formatNumber(people)), style: AppTextStyles.caption),
            ]),
          ),
        );
    return SliverPadding(
      padding: AppSpacing.page,
      sliver: SliverList.list(children: <Widget>[
        RqCard(
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            total(l.salPaid, p.paidTotal, paid.length, AppColors.positive),
            const SizedBox(width: AppSpacing.md),
            total(l.salDue, p.dueTotal, due.length,
                due.isEmpty ? Theme.of(context).colorScheme.onSurface : AppColors.warning),
          ]),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(due.isEmpty ? l.salAllPaid : l.salPrivate, style: AppTextStyles.caption),
        const SizedBox(height: AppSpacing.md),
        if (due.isNotEmpty) RqButton.primary(label: l.salRecord, onPressed: () => _pay(context, due)),
        if (p.withoutSalary > 0) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(l.salNoSalary(formatNumber(p.withoutSalary)),
              style: AppTextStyles.caption.copyWith(color: AppColors.warning.ink(context))),
        ],
        const SizedBox(height: AppSpacing.md),
        RqCard(
          padding: EdgeInsets.zero,
          child: Column(children: <Widget>[
            for (final (int i, PayrollLine e) in <PayrollLine>[...due, ...paid].indexed) ...<Widget>[
              if (i > 0) const RqRowDivider(startInset: 68),
              RqListRow(
                leading: RqIconTile(
                    initials: e.name.characters.first.toUpperCase(),
                    color: e.isPaid ? AppColors.positive : AppColors.warning),
                title: isolateText(e.name),
                subtitle: <String>[
                  if (e.job?.trim().isNotEmpty ?? false) isolateText(e.job!),
                  if (e.paidAt != null) '${l.salPaid} ${formatDayMonth(e.paidAt!)}' else l.salDue,
                ].join(' · '),
                trailingText: e.amount == 0 ? '—' : formatMoney(e.amount, currencyCode: currency),
                showChevron: false,
              ),
            ],
          ]),
        ),
        if (paid.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          RqButton.ghost(label: l.salUndo, onPressed: () => _undo(context, p)),
        ],
      ]),
    );
  }
}

/// Check each person's salary, then record the whole month in one step.
class PaySalariesPage extends StatefulWidget {
  const PaySalariesPage({required this.cubit, required this.people, required this.currency, super.key});
  final SalariesCubit cubit;
  final List<PayrollLine> people;
  final String currency;

  @override
  State<PaySalariesPage> createState() => _PaySalariesPageState();
}

class _PaySalariesPageState extends State<PaySalariesPage> {
  late final List<({PayrollLine person, TextEditingController gross, TextEditingController deductions})> _rows =
      <({PayrollLine person, TextEditingController gross, TextEditingController deductions})>[
    for (final PayrollLine p in widget.people)
      (
        person: p,
        gross: TextEditingController(text: _text(p.gross ?? p.salary)),
        deductions: TextEditingController(text: _text(p.deductions == 0 ? null : p.deductions)),
      ),
  ];
  DateTime _paidAt = DateUtils.dateOnly(DateTime.now());
  bool _busy = false;
  Failure? _failure;

  static String _text(double? v) =>
      v == null ? '' : (v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2));

  @override
  void dispose() {
    for (final r in _rows) {
      r.gross.dispose();
      r.deductions.dispose();
    }
    super.dispose();
  }

  List<PayLine> get _lines => <PayLine>[
        for (final r in _rows)
          (employeeId: r.person.employeeId, gross: numberOf(r.gross) ?? 0, deductions: numberOf(r.deductions) ?? 0),
      ];

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    final Failure? f = await widget.cubit.pay(paidAt: _paidAt, lines: _lines);
    if (!mounted) return;
    if (f == null) return Navigator.of(context).pop(true);
    setState(() {
      _busy = false;
      _failure = f;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<PayLine> lines = _lines;
    final double total = lines.fold(0, (double s, PayLine p) => s + (p.gross - p.deductions).clamp(0, double.infinity));
    final bool ok = lines.any((PayLine p) => p.gross > 0) && !lines.any((PayLine p) => p.deductions > p.gross);
    const TextInputType keyboard = TextInputType.numberWithOptions(decimal: true);
    return Scaffold(
      appBar: RqAppBar(title: formatMonth(widget.cubit.month)),
      body: Column(children: <Widget>[
        Expanded(
          child: ListView.separated(
            padding: AppSpacing.page,
            itemCount: _rows.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, int i) {
              if (i == 0) {
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                  Text(l.salNoMove, style: AppTextStyles.body),
                  const SizedBox(height: AppSpacing.md),
                  RqDatePicker(
                    label: l.salPaidOn,
                    valueLabel: formatDate(_paidAt),
                    initialDate: _paidAt,
                    firstDate: DateTime(_paidAt.year - 2),
                    lastDate: DateTime.now(),
                    doneLabel: l.done,
                    onChanged: (DateTime d) => setState(() => _paidAt = d),
                  ),
                ]);
              }
              final row = _rows[i - 1];
              return RqCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                  Text(isolateText(row.person.name), style: AppTextStyles.bodyStrong),
                  if (row.person.job?.trim().isNotEmpty ?? false) Text(row.person.job!, style: AppTextStyles.caption),
                  const SizedBox(height: AppSpacing.sm),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                    Expanded(
                      child: RqField(
                          controller: row.gross,
                          label: l.salSalary,
                          hint: '0',
                          keyboardType: keyboard,
                          inputFormatters: numberInput(),
                          onChanged: (_) => setState(() {})),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: RqField(
                        controller: row.deductions,
                        label: l.salDeductions,
                        hint: '0',
                        keyboardType: keyboard,
                        inputFormatters: numberInput(),
                        onChanged: (_) => setState(() {}),
                        errorText: lines[i - 1].deductions > lines[i - 1].gross ? l.salTooMuch : null,
                      ),
                    ),
                  ]),
                ]),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (_failure != null) RqInlineError(failureText(l, _failure!)),
                  RqButton.primary(
                    label: '${l.salRecord} · ${formatMoney(total, currencyCode: widget.currency)}',
                    loading: _busy,
                    onPressed: ok ? _save : null,
                  ),
                ]),
          ),
        ),
      ]),
    );
  }
}
