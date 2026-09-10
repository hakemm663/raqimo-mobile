import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/income_expense_chart.dart';
import '../widgets/needs_attention_banner.dart';
import '../widgets/net_profit_card.dart';
import '../widgets/stat_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DashboardCubit>(
      create: (BuildContext context) {
        final DashboardCubit cubit = getIt<DashboardCubit>();
        // The dashboard needs a businessId (sent as x-business-id) to fetch.
        // On cold start the BusinessContext may still be loading, so only
        // fetch once it's ready — the listener below covers the async case.
        if (context.read<BusinessContextCubit>().state
            is BusinessContextLoaded) {
          cubit.loadCurrentMonth();
        }
        return cubit;
      },
      child: BlocListener<BusinessContextCubit, BusinessContextState>(
        // Fire (or re-fire) the load when the business context resolves or
        // the active business changes.
        listenWhen: (BusinessContextState prev, BusinessContextState curr) =>
            curr is BusinessContextLoaded,
        listener: (BuildContext context, BusinessContextState state) {
          context.read<DashboardCubit>().loadCurrentMonth();
        },
        child: const _DashboardView(),
      ),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          const _AmbientGlow(),
          SafeArea(
            bottom: false,
            child: BlocBuilder<DashboardCubit, DashboardState>(
              builder: (BuildContext context, DashboardState state) {
                return RefreshIndicator(
                  onRefresh: () =>
                      context.read<DashboardCubit>().loadCurrentMonth(),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: <Widget>[
                      const DashboardHeader(),
                      const SizedBox(height: 20),
                      ..._buildBody(context, state),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBody(BuildContext context, DashboardState state) {
    return switch (state) {
      DashboardInitial() || DashboardLoading() => <Widget>[
          const SizedBox(height: 120),
          const Center(child: CircularProgressIndicator()),
        ],
      DashboardError(:final String message) => <Widget>[
          const SizedBox(height: 80),
          _ErrorView(
            message: message,
            onRetry: () => context.read<DashboardCubit>().loadCurrentMonth(),
          ),
        ],
      DashboardLoaded(:final data) when _isEmpty(data) => <Widget>[
          const SizedBox(height: 60),
          _EmptyDashboardView(onCreateInvoice: () => context.go('/invoices')),
        ],
      DashboardLoaded(:final data) => <Widget>[
          NetProfitCard(summary: data),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: <Widget>[
              StatCard(
                label: 'Revenue',
                value:
                    formatMoney(data.revenue, currencyCode: data.currencyCode),
                changeLabel: formatChangePct(data.revenueChangePct),
                isPositiveChange: data.revenueChangePct >= 0,
                accent: AppColors.brandBlue,
                icon: Icons.receipt_long_outlined,
              ),
              StatCard(
                label: 'Collected',
                value: formatMoney(data.collected,
                    currencyCode: data.currencyCode),
                changeLabel: formatChangePct(data.collectedChangePct),
                isPositiveChange: data.collectedChangePct >= 0,
                accent: AppColors.positive,
                icon: Icons.check_circle_outline,
              ),
              StatCard(
                label: 'Expenses',
                value:
                    formatMoney(data.expenses, currencyCode: data.currencyCode),
                changeLabel: formatChangePct(data.expensesChangePct),
                isPositiveChange: data.expensesChangePct <= 0,
                accent: AppColors.negative,
                icon: Icons.trending_down_rounded,
              ),
              StatCard(
                label: 'Outstanding',
                value: formatMoney(data.outstanding,
                    currencyCode: data.currencyCode),
                changeLabel: '${data.outstandingInvoiceCount} invoices',
                isPositiveChange: null,
                accent: AppColors.warning,
                icon: Icons.hourglass_empty_rounded,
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
                  Text('Income vs Expenses',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  IncomeExpenseChart(trend: data.trend),
                ],
              ),
            ),
          ),
        ],
    };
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

/// Ambient blue→green radial glow behind the top of the dashboard. Gives
/// the header depth without a hard color band, in both themes.
class _AmbientGlow extends StatelessWidget {
  const _AmbientGlow();

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double blueAlpha = isDark ? 0.22 : 0.12;
    final double greenAlpha = isDark ? 0.16 : 0.10;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: 320,
      child: IgnorePointer(
        child: Stack(
          children: <Widget>[
            Positioned(
              top: -80,
              left: -60,
              child: _Blob(
                  color: AppColors.glowBlue.withValues(alpha: blueAlpha),
                  size: 280),
            ),
            Positioned(
              top: -40,
              right: -70,
              child: _Blob(
                  color: AppColors.glowGreen.withValues(alpha: greenAlpha),
                  size: 260),
            ),
          ],
        ),
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: <Color>[color, color.withValues(alpha: 0)],
        ),
      ),
    );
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
