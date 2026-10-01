import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_count_text.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/gradient_fab.dart';
import '../../../../core/widgets/raqimo_header.dart';
import '../cubit/expenses_cubit.dart';
import '../cubit/expenses_state.dart';
import '../widgets/expense_tile.dart';
import 'create_expense_page.dart';

class ExpensesPage extends StatelessWidget {
  const ExpensesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ExpensesCubit>()..load(),
      child: const _ExpensesView(),
    );
  }
}

class _ExpensesView extends StatelessWidget {
  const _ExpensesView();

  Future<void> _openCreate(BuildContext context) async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const CreateExpensePage()),
    );
    if (ok == true && context.mounted) await context.read<ExpensesCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            const RaqimoHeader(title: 'Expenses'),
            Expanded(
              child: BlocBuilder<ExpensesCubit, ExpensesState>(
                builder: (context, state) => switch (state) {
                  ExpensesLoading() =>
                    const Center(child: CircularProgressIndicator()),
                  ExpensesError(:final message) => Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(message),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => context.read<ExpensesCubit>().load(),
                          child: const Text('Retry'),
                        ),
                      ]),
                    ),
                  ExpensesLoaded(:final expenses) when expenses.isEmpty =>
                    _EmptyView(onAdd: () => _openCreate(context)),
                  ExpensesLoaded(:final expenses) => RefreshIndicator(
                      onRefresh: () => context.read<ExpensesCubit>().load(),
                      child: CustomScrollView(slivers: [
                        SliverToBoxAdapter(
                          child: _TotalBanner(
                            total: state.totalAmount,
                            count: expenses.length,
                            currencyCode: state.currencyCode,
                          ),
                        ),
                        SliverList.separated(
                          itemCount: expenses.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 4),
                          itemBuilder: (_, i) => ExpenseTile(
                            expense: expenses[i],
                            onOpenReceipt: () async {
                              final (String? url, String? err) =
                                  await context.read<ExpensesCubit>().receiptUrl(expenses[i].id);
                              if (url != null) {
                                await launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView);
                              } else if (err != null && context.mounted) {
                                AppSnackbar.error(context, err);
                              }
                            },
                            onDelete: () async {
                              final String? err = await context
                                  .read<ExpensesCubit>()
                                  .delete(expenses[i].id);
                              if (err != null && context.mounted) {
                                AppSnackbar.error(context, err);
                              }
                            },
                          ),
                        ),
                        const SliverPadding(
                            padding: EdgeInsets.only(bottom: 108)),
                      ]),
                    ),
                },
              ),
            ),
          ],
        ),
      ),
      // Bottom-right so it never crowds the centre AI button.
      floatingActionButton: GradientFab(
        heroTag: 'fab_record_expense',
        icon: Icons.add,
        onPressed: () => _openCreate(context),
      ),
    );
  }
}

class _TotalBanner extends StatelessWidget {
  const _TotalBanner({required this.total, required this.count, required this.currencyCode});
  final double total;
  final int count;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Total this period', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            AnimatedCountText.money(
              total,
              currencyCode: currencyCode,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppColors.negative, fontWeight: FontWeight.w700,
              ),
            ),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.negative.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count expense${count == 1 ? '' : 's'}',
            style: const TextStyle(color: AppColors.negative, fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ]),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              color: AppColors.negative.withValues(alpha: 0.1), shape: BoxShape.circle,
            ),
            child: const Icon(Icons.receipt_long_outlined, size: 36, color: AppColors.negative),
          ),
          const SizedBox(height: 20),
          Text('No expenses yet', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            'Track your business expenses to see accurate profit & loss.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Record first expense'),
          ),
        ]),
      ),
    );
  }
}
