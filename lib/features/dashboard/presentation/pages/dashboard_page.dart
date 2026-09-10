import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../widgets/income_expense_chart.dart';
import '../widgets/needs_attention_banner.dart';
import '../widgets/net_profit_card.dart';
import '../widgets/stat_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DashboardCubit>(
      create: (_) => getIt<DashboardCubit>()..loadCurrentMonth(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const RaqimoAppBar(title: 'Good morning 👋'),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (BuildContext context, DashboardState state) {
          return switch (state) {
            DashboardInitial() || DashboardLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            DashboardError(:final String message) => _ErrorView(
                message: message,
                onRetry: () => context.read<DashboardCubit>().loadCurrentMonth(),
              ),
            DashboardLoaded(:final data) when _isEmpty(data) => _EmptyDashboardView(
                // Invoices (Phase 2) isn't built yet — routes to that tab's
                // placeholder rather than a page that doesn't exist.
                onCreateInvoice: () => context.go('/invoices'),
              ),
            DashboardLoaded(:final data) => RefreshIndicator(
                onRefresh: () => context.read<DashboardCubit>().loadCurrentMonth(),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    NetProfitCard(summary: data),
                    const SizedBox(height: 12),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.6,
                      children: <Widget>[
                        StatCard(
                          label: 'Revenue',
                          value: formatMoney(data.revenue, currencyCode: data.currencyCode),
                          changeLabel: formatChangePct(data.revenueChangePct),
                          isPositiveChange: data.revenueChangePct >= 0,
                        ),
                        StatCard(
                          label: 'Collected',
                          value: formatMoney(data.collected, currencyCode: data.currencyCode),
                          changeLabel: formatChangePct(data.collectedChangePct),
                          isPositiveChange: data.collectedChangePct >= 0,
                        ),
                        StatCard(
                          label: 'Expenses',
                          value: formatMoney(data.expenses, currencyCode: data.currencyCode),
                          changeLabel: formatChangePct(data.expensesChangePct),
                          isPositiveChange: data.expensesChangePct <= 0,
                        ),
                        StatCard(
                          label: 'Outstanding',
                          value: formatMoney(data.outstanding, currencyCode: data.currencyCode),
                          changeLabel: '${data.outstandingInvoiceCount} invoices',
                          isPositiveChange: null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    NeedsAttentionBanner(
                      outstandingAmount: data.outstanding,
                      invoiceCount: data.outstandingInvoiceCount,
                      currencyCode: data.currencyCode,
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text('Income vs Expenses', style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 12),
                            IncomeExpenseChart(trend: data.trend),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          };
        },
      ),
    );
  }

  /// True for a brand-new business with nothing recorded yet — shows the
  /// get-started state instead of a grid of literal zeros.
  bool _isEmpty(DashboardSummary data) {
    return data.revenue == 0 &&
        data.expenses == 0 &&
        data.outstandingInvoiceCount == 0 &&
        data.trend.every((TrendPoint t) => t.income == 0 && t.expenses == 0);
  }
}

class _EmptyDashboardView extends StatelessWidget {
  const _EmptyDashboardView({required this.onCreateInvoice});

  final VoidCallback onCreateInvoice;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.receipt_long_outlined, size: 56),
            const SizedBox(height: 16),
            Text(
              'Your dashboard starts here',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first invoice or log an expense to see your '
              'profit, revenue, and trends come to life.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onCreateInvoice,
              child: const Text('Create your first invoice'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
