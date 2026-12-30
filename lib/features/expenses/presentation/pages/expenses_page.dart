import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/utils/share_origin.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/fixed_costs.dart';
import '../../domain/expenses_csv.dart';
import '../../domain/usecases/receipts.dart';
import '../cubit/expenses_cubit.dart';
import '../cubit/expenses_state.dart';
import '../cubit/fixed_costs_cubits.dart';
import '../widgets/expense_labels.dart';
import '../widgets/receipt_picker.dart';
import 'create_expense_page.dart';
import '../../../../core/widgets/photo_view_page.dart';
import 'regular_costs_page.dart';
import 'salaries_page.dart';

/// What was spent, month by month. A tap opens the expense and its receipt.
class ExpensesPage extends StatelessWidget {
  const ExpensesPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<ExpensesCubit>(create: (_) => getIt<ExpensesCubit>()..load()),
          BlocProvider<RegularCostsCubit>(create: (_) => getIt<RegularCostsCubit>()..load()),
          // Read only once we know this person is a manager.
          BlocProvider<SalariesCubit>(create: (_) => getIt<SalariesCubit>()),
        ],
        child: Builder(
          builder: (BuildContext ctx) => LiveRefresh(
            routes: const <String>{'expenses'},
            onNews: () => ctx.read<ExpensesCubit>().load(quiet: true),
            child: ExpensesView(currency: getIt<BusinessContextCubit>().currencyCode),
          ),
        ),
      );
}

class ExpensesView extends StatefulWidget {
  const ExpensesView({required this.currency, this.pick = pickReceipt, super.key});
  final String currency;

  /// Replaced in tests, where there is no camera.
  final Future<ReceiptFile?> Function(BuildContext context) pick;

  @override
  State<ExpensesView> createState() => _ExpensesViewState();
}

class _ExpensesViewState extends State<ExpensesView> {
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _askSalaries(context.read<ExpensesCubit>().state);
  }

  /// Only managers may read them, so not before we know who this is.
  void _askSalaries(ExpensesState s) {
    if (s is ExpensesLoaded && s.isManager) context.read<SalariesCubit>().load(quiet: true);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _costs(ExpensesLoaded s) async {
    final RegularCostsCubit costs = context.read<RegularCostsCubit>();
    final ExpensesCubit cubit = context.read<ExpensesCubit>();
    await Navigator.of(context, rootNavigator: true).push<void>(MaterialPageRoute<void>(
      builder: (_) => BlocProvider<RegularCostsCubit>.value(
          value: costs, child: RegularCostsPage(currency: widget.currency, canWrite: s.canWrite)),
    ));
    if (costs.changed && !cubit.isClosed) {
      costs.changed = false;
      await cubit.load(quiet: true);
    }
  }

  Future<void> _salaries() async {
    final SalariesCubit salaries = context.read<SalariesCubit>();
    final ExpensesCubit cubit = context.read<ExpensesCubit>();
    await Navigator.of(context, rootNavigator: true).push<void>(MaterialPageRoute<void>(
      builder: (_) =>
          BlocProvider<SalariesCubit>.value(value: salaries, child: SalariesPage(currency: widget.currency)),
    ));
    if (salaries.changed && !cubit.isClosed) {
      salaries.changed = false;
      await cubit.load(quiet: true);
    }
  }

  Future<void> _export(List<Expense> shown) async {
    final String failed = AppLocalizations.of(context)!.tillShareFailed;
    try {
      await SharePlus.instance.share(ShareParams(
        files: <XFile>[
          XFile.fromData(utf8.encode(expensesCsv(shown)), name: 'raqimo-expenses.csv', mimeType: 'text/csv')
        ],
        fileNameOverrides: const <String>['raqimo-expenses.csv'],
        sharePositionOrigin: shareOrigin(context),
      ));
    } catch (_) {
      if (mounted) AppSnackbar.error(context, failed);
    }
  }

  Future<void> _edit(Expense e) async {
    final ExpensesCubit cubit = context.read<ExpensesCubit>();
    final bool? saved = await Navigator.of(context, rootNavigator: true)
        .push<bool>(MaterialPageRoute<bool>(builder: (_) => CreateExpensePage(expense: e)));
    if (saved == true && !cubit.isClosed) await cubit.load(quiet: true);
  }

  Future<void> _create(BuildContext context) async {
    final ExpensesCubit cubit = context.read<ExpensesCubit>();
    final bool? saved = await Navigator.of(context, rootNavigator: true)
        .push<bool>(MaterialPageRoute<bool>(builder: (_) => const CreateExpensePage()));
    if (saved == true && !cubit.isClosed) await cubit.load(quiet: true);
  }

  Future<void> _open(BuildContext context, Expense e) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ExpensesCubit cubit = context.read<ExpensesCubit>();
    final bool canWrite = switch (cubit.state) { ExpensesLoaded(:final bool canWrite) => canWrite, _ => false };
    final _Do? choice = await RqSheet.show<_Do>(
        context: context, title: isolateText(e.description), builder: (_) => _Details(e, canWrite: canWrite));
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case _Do.view:
        final Either<Failure, String> r = await cubit.receiptUrl(e.id);
        if (!context.mounted) return;
        await r.fold<Future<void>>(
          (Failure f) async => AppSnackbar.error(context, failureText(l, f)),
          (String url) => PhotoViewPage.openUrl(context, url, title: AppLocalizations.of(context)!.receiptTitle),
        );
      case _Do.edit:
        await _edit(e);
      case _Do.attach:
        final ReceiptFile? file = await widget.pick(context);
        if (file == null) return;
        final Failure? f = await cubit.attach(e.id, file);
        if (!context.mounted) return;
        f == null ? AppSnackbar.success(context, l.receiptAdded) : AppSnackbar.error(context, failureText(l, f));
      case _Do.delete:
        final bool yes = await RqDialog.confirm(
              context: context,
              title: l.deleteExpenseTitle,
              message: l.deleteExpenseBody(isolateText(e.description)),
              confirmLabel: l.delete,
              cancelLabel: l.cancel,
              destructive: true,
            ) ??
            false;
        if (!yes) return;
        final Failure? f = await cubit.delete(e.id);
        if (f != null && context.mounted) AppSnackbar.error(context, failureText(l, f));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ExpensesCubit cubit = context.read<ExpensesCubit>();
    return Scaffold(
      appBar: RqAppBar(title: l.expensesTitle, actions: <Widget>[
        BlocBuilder<ExpensesCubit, ExpensesState>(
          builder: (_, ExpensesState s) => s is! ExpensesLoaded
              ? const SizedBox.shrink()
              : Row(mainAxisSize: MainAxisSize.min, spacing: AppSpacing.sm, children: <Widget>[
                  if (s.shown.isNotEmpty)
                    RqIconChip(
                        tooltip: l.expenseExport,
                        onTap: () => _export(s.shown),
                        child: const Icon(Icons.ios_share_rounded)),
                  if (s.canWrite)
                    RqIconChip(
                        tooltip: l.recordExpense, onTap: () => _create(context), child: const Icon(Icons.add_rounded)),
                ]),
        ),
      ]),
      body: RqRefresh(
        onRefresh: () => cubit.load(quiet: true),
        child: BlocConsumer<ExpensesCubit, ExpensesState>(
          listenWhen: (ExpensesState a, ExpensesState b) => a is! ExpensesLoaded && b is ExpensesLoaded,
          listener: (_, ExpensesState s) => _askSalaries(s),
          builder: (BuildContext ctx, ExpensesState s) => CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              ...switch (s) {
                ExpensesLoading() => <Widget>[
                    SliverPadding(
                      padding: AppSpacing.page,
                      sliver: SliverList.separated(
                        itemCount: 6,
                        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                        itemBuilder: (_, int i) => RqSkeleton(height: i == 0 ? 104 : 64, radius: 20),
                      ),
                    ),
                  ],
                ExpensesFailed(:final Failure failure) => <Widget>[
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: RqErrorState(
                          title: l.loadExpensesError,
                          message: failureText(l, failure),
                          retryLabel: l.retry,
                          onRetry: cubit.load),
                    ),
                  ],
                ExpensesLoaded(expenses: []) => <Widget>[
                    _fixed(s),
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: RqEmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: l.noExpensesYet,
                        message: l.trackExpensesBody,
                        actionLabel: s.canWrite ? l.recordFirstExpense : null,
                        onAction: s.canWrite ? () => _create(context) : null,
                      ),
                    ),
                  ],
                ExpensesLoaded() => _list(context, l, s),
              },
              SliverPadding(padding: EdgeInsets.only(bottom: pageBottomPadding(context))),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _list(BuildContext context, AppLocalizations l, ExpensesLoaded s) {
    final List<Expense> all = s.shown;
    final ExpensesCubit cubit = context.read<ExpensesCubit>();
    return <Widget>[
      _fixed(s),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
        sliver: SliverToBoxAdapter(
          child: RqSearchField(
            controller: _search,
            hint: l.expenseSearch,
            onChanged: cubit.search,
            onClear: () {
              _search.clear();
              cubit.search('');
            },
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(spacing: AppSpacing.sm, children: <Widget>[
              for (final String? c in <String?>[null, ...s.categories])
                RqChip(
                  label: c == null ? l.filterAll : expenseCategoryLabel(l, c),
                  selected: s.category == c,
                  onTap: () => cubit.showCategory(c),
                ),
            ]),
          ),
        ),
      ),
      if (s.isFiltered)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
          sliver: SliverToBoxAdapter(
            child: Text(
              all.isEmpty
                  ? l.expenseNone
                  : '${l.expenseShown}: ${formatMoney(all.fold(0, (double t, Expense e) => t + e.amount), currencyCode: widget.currency)} · ${l.expenseCount(all.length)}',
              style: AppTextStyles.bodyStrong,
            ),
          ),
        ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        sliver: SliverList.builder(
          itemCount: all.length,
          itemBuilder: (_, int i) {
            final Expense e = all[i];
            final bool newMonth =
                i == 0 || e.spentAt.month != all[i - 1].spentAt.month || e.spentAt.year != all[i - 1].spentAt.year;
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
              // A month's total only when the whole month is on screen.
              if (newMonth && !s.isFiltered)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
                  child: Row(children: <Widget>[
                    Expanded(
                      child: Semantics(
                          header: true,
                          child: Text(l.expenseMonthTotal(formatMonth(e.spentAt)), style: AppTextStyles.bodyStrong)),
                    ),
                    Text(formatMoney(s.totalOf(e.spentAt), currencyCode: e.currency), style: AppTextStyles.title),
                  ]),
                ),
              ExpenseRow(e, onTap: () => _open(context, e)),
            ]);
          },
        ),
      ),
    ];
  }

  /// Rent and salaries: what must be paid whatever is sold.
  Widget _fixed(ExpensesLoaded s) => SliverPadding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
        sliver: SliverToBoxAdapter(
          child: RqCard(
            padding: EdgeInsets.zero,
            child: Column(children: <Widget>[
              BlocBuilder<RegularCostsCubit, FixedState<RegularCosts>>(
                builder: (BuildContext ctx, FixedState<RegularCosts> c) {
                  final AppLocalizations l = AppLocalizations.of(ctx)!;
                  final RegularCosts? data = c.data;
                  return RqListRow(
                    leading: const RqIconTile(icon: Icons.event_repeat_outlined, color: AppColors.moneyOut),
                    title: l.costsTitle,
                    subtitle: c.failure != null
                        ? l.costsLoadError
                        : data == null || data.items.isEmpty
                            ? l.costsHint
                            : l.costsAbout(formatMoney(data.monthlyTotal, currencyCode: widget.currency)),
                    onTap: () => _costs(s),
                  );
                },
              ),
              const RqRowDivider(startInset: 68),
              RqListRow(
                leading: const RqIconTile(icon: Icons.savings_outlined, color: AppColors.brandBlue),
                title: AppLocalizations.of(context)!.budgetsTitle,
                subtitle: AppLocalizations.of(context)!.budgetsHint,
                onTap: () => context.push('/budgets'),
              ),
              if (s.isManager) ...<Widget>[
                const RqRowDivider(startInset: 68),
                BlocBuilder<SalariesCubit, FixedState<MonthPayroll>>(
                  builder: (BuildContext ctx, FixedState<MonthPayroll> p) {
                    final AppLocalizations l = AppLocalizations.of(ctx)!;
                    final MonthPayroll? data = p.data;
                    final String month = formatMonth(ctx.read<SalariesCubit>().month);
                    return RqListRow(
                      leading: const RqIconTile(icon: Icons.group_outlined, color: AppColors.brandTeal),
                      title: l.salTitle,
                      subtitle: p.failure != null
                          ? l.salLoadError
                          : data == null
                              ? month
                              : data.people.isEmpty
                                  ? l.salEmpty
                                  : data.due.isEmpty
                                      ? '$month · ${l.salAllPaid}'
                                      : '$month · ${l.salDue} ${formatMoney(data.dueTotal, currencyCode: widget.currency)}',
                      onTap: _salaries,
                    );
                  },
                ),
              ],
            ]),
          ),
        ),
      );
}

class ExpenseRow extends StatelessWidget {
  const ExpenseRow(this.expense, {this.onTap, super.key});
  final Expense expense;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Expense e = expense;
    return RqListRow(
      leading: RqIconTile(icon: expenseCategoryIcon(e.category), color: AppColors.moneyOut),
      title: isolateText(e.description),
      subtitle: '${expenseCategoryLabel(l, e.category)} · ${formatDayMonth(e.spentAt)}',
      trailing: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        if (e.hasReceipt) ...<Widget>[
          Icon(Icons.receipt_long_outlined, size: 18, color: AppColors.brandTeal, semanticLabel: l.receiptAttached),
          const SizedBox(width: AppSpacing.sm),
        ],
        Text(formatMoney(e.amount, currencyCode: e.currency), style: AppTextStyles.bodyStrong),
      ]),
      showChevron: false,
      onTap: onTap,
    );
  }
}

enum _Do { view, attach, edit, delete }

class _Details extends StatelessWidget {
  const _Details(this.expense, {required this.canWrite});
  final bool canWrite;
  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Expense e = expense;
    void done(_Do v) => Navigator.of(context).pop(v);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: <Widget>[
      Text(formatMoney(e.amount, currencyCode: e.currency), style: AppTextStyles.metricValue),
      const SizedBox(height: AppSpacing.xs),
      Text('${expenseCategoryLabel(l, e.category)} · ${formatDate(e.spentAt)}', style: AppTextStyles.body),
      const SizedBox(height: AppSpacing.lg),
      if (e.hasReceipt)
        RqButton.primary(label: l.receiptView, icon: Icons.receipt_long_outlined, onPressed: () => done(_Do.view))
      else if (canWrite)
        RqButton.primary(label: l.receiptAdd, icon: Icons.photo_camera_outlined, onPressed: () => done(_Do.attach)),
      if (e.isPayroll) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        Text(l.expensePayroll, style: AppTextStyles.body),
      ] else if (canWrite) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        Row(children: <Widget>[
          Expanded(child: RqButton.secondary(label: l.expenseEdit, onPressed: () => done(_Do.edit))),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: RqButton.danger(label: l.delete, onPressed: () => done(_Do.delete))),
        ]),
      ],
    ]);
  }
}
