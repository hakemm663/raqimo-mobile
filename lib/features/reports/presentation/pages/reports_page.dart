import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/animated_count_text.dart';
import '../../../../core/widgets/raqimo_bottom_nav_bar.dart';
import '../../../../core/widgets/raqimo_header.dart';
import '../../domain/entities/report_summary.dart';
import '../cubit/reports_cubit.dart';
import '../cubit/reports_state.dart';
import '../widgets/report_charts.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ReportsCubit>(
      create: (_) => getIt<ReportsCubit>()..load(),
      child: const _ReportsView(),
    );
  }
}

class _ReportsView extends StatelessWidget {
  const _ReportsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<ReportsCubit, ReportsState>(
          builder: (BuildContext context, ReportsState state) {
            final ReportsPeriod period = switch (state) {
              ReportsLoading(:final period) => period,
              ReportsLoaded(:final period) => period,
              ReportsError(:final period) => period,
            };
            return Column(
              children: <Widget>[
                RaqimoHeader(title: AppLocalizations.of(context)!.analysisTitle),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => context.read<ReportsCubit>().load(period),
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(16, 8, 16,
                          RaqimoBottomNavBar.listClearance(context)),
                      children: <Widget>[
                        Text(AppLocalizations.of(context)!.analysisSubtitle,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary,
                                )),
                        const SizedBox(height: 16),
                        _PeriodSelector(
                          selected: period,
                          onSelect: (ReportsPeriod p) =>
                              context.read<ReportsCubit>().load(p),
                        ),
                        const SizedBox(height: 16),
                        ..._buildBody(context, state),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildBody(BuildContext context, ReportsState state) {
    return switch (state) {
      ReportsLoading() => <Widget>[
          const SizedBox(height: 120),
          const Center(child: CircularProgressIndicator()),
        ],
      ReportsError(:final message) => <Widget>[
          const SizedBox(height: 80),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => context.read<ReportsCubit>().load(),
                  child: Text(AppLocalizations.of(context)!.retry),
                ),
              ],
            ),
          ),
        ],
      ReportsLoaded() => _sections(context, state),
    };
  }

  List<Widget> _sections(BuildContext context, ReportsLoaded d) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String cur = d.currencyCode;
    return <Widget>[
      // ── This period in brief AI-style card ────────────────────────────
      _BriefCard(summary: d.summary, currencyCode: cur),
      const SizedBox(height: 12),
      // ── 4 KPI tiles ───────────────────────────────────────────────────
      GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.5,
        children: <Widget>[
          _KpiCard(
              label: l.revenue,
              amount: d.summary.revenue,
              currencyCode: cur,
              accent: AppColors.brandBlue,
              icon: Icons.trending_up_rounded),
          _KpiCard(
              label: l.netProfit,
              amount: d.summary.netProfit,
              currencyCode: cur,
              accent: AppColors.positive,
              icon: Icons.savings_outlined),
          _KpiCard(
              label: l.collected,
              amount: d.summary.collected,
              currencyCode: cur,
              accent: AppColors.brand,
              icon: Icons.check_circle_outline),
          _KpiCard(
              label: l.outstanding,
              amount: d.summary.outstanding,
              currencyCode: cur,
              accent: AppColors.warning,
              icon: Icons.hourglass_empty_rounded),
        ],
      ),
      const SizedBox(height: 12),
      // ── Collection rate meter ─────────────────────────────────────────
      _CollectionRateCard(rate: d.summary.collectionRate),
      const SizedBox(height: 12),
      // ── Money in vs out (straight lines, clamped ≥0) ─────────────────
      _Section(
        title: l.incomeVsExpenses,
        child: ReportSeriesChart(series: d.series),
      ),
      const SizedBox(height: 12),
      // ── Best customers ────────────────────────────────────────────────
      _Section(
        title: l.reportsTopCustomers,
        child: _TopCustomers(data: d, currencyCode: cur),
      ),
      const SizedBox(height: 12),
      // ── Expenses donut ────────────────────────────────────────────────
      _Section(
        title: l.reportsExpensesByCategory,
        child: ExpenseCategoryDonut(
            categories: d.expensesByCategory, currencyCode: cur),
      ),
      const SizedBox(height: 12),
      // ── Aging ─────────────────────────────────────────────────────────
      _Section(
        title: l.reportsReceivablesAging,
        child: AgingBars(buckets: d.aging, currencyCode: cur),
      ),
    ];
  }
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.selected, required this.onSelect});
  final ReportsPeriod selected;
  final ValueChanged<ReportsPeriod> onSelect;

  String _label(BuildContext context, ReportsPeriod period) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return switch (period) {
      ReportsPeriod.thisMonth => l.reportsThisMonth,
      ReportsPeriod.lastMonth => l.reportsLastMonth,
      ReportsPeriod.last3Months => l.reportsLast3Months,
      ReportsPeriod.thisYear => l.reportsThisYear,
    };
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final ReportsPeriod p in ReportsPeriod.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(_label(context, p)),
                selected: selected == p,
                onSelected: (_) => onSelect(p),
              ),
            ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.amount,
    required this.currencyCode,
    required this.accent,
    required this.icon,
  });
  final String label;
  final double amount;
  final String currencyCode;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 15, color: accent),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(label,
                      style: Theme.of(context).textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            const Spacer(),
            AnimatedCountText.money(
              amount,
              currencyCode: currencyCode,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectionRateCard extends StatelessWidget {
  const _CollectionRateCard({required this.rate});

  /// Null => no invoices issued in-period (denominator = 0): show "—",
  /// never "0%" (METRICS.md §6-pre).
  final double? rate;

  @override
  Widget build(BuildContext context) {
    final double? r = rate;
    final double clamped = ((r ?? 0) / 100).clamp(0.0, 1.0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(AppLocalizations.of(context)!.collectionRate,
                    style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                if (r == null)
                  Text('—',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700, color: AppColors.brand))
                else
                  AnimatedCountText(
                    value: r,
                    formatter: (double v) => '${v.toStringAsFixed(0)}%',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700, color: AppColors.brand),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: clamped),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double v, _) =>
                    LinearProgressIndicator(
                  value: v,
                  minHeight: 8,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.06),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.brand),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopCustomers extends StatelessWidget {
  const _TopCustomers({required this.data, required this.currencyCode});
  final ReportsLoaded data;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    if (data.topCustomers.isEmpty) {
      return SizedBox(
        height: 60,
        child: Center(
          child: Text(AppLocalizations.of(context)!.reportsNoCustomerActivity,
              style: Theme.of(context).textTheme.bodySmall),
        ),
      );
    }
    return Column(
      children: <Widget>[
        for (int i = 0; i < data.topCustomers.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.brand.withValues(alpha: 0.15),
                  child: Text('${i + 1}',
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brand)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(data.topCustomers[i].name,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium),
                ),
                Text(
                  formatMoney(data.topCustomers[i].total,
                      currencyCode: currencyCode),
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

/// "This Period in Brief" — a gradient card with a plain-language summary
/// computed from [ReportSummary]. Mirrors the web's "this month in brief" AI
/// insight card but is fully client-side (no extra API call).
class _BriefCard extends StatelessWidget {
  const _BriefCard({required this.summary, required this.currencyCode});
  final ReportSummary summary;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isArabic =
        Localizations.localeOf(context).languageCode == 'ar';
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final String revenue =
        formatMoney(summary.revenue, currencyCode: currencyCode);
    final String collected =
        formatMoney(summary.collected, currencyCode: currencyCode);
    final String profit =
        formatMoney(summary.netProfit.abs(), currencyCode: currencyCode);
    final bool isLoss = summary.netProfit < 0;
    final double rate =
        summary.collectionRate.clamp(0.0, 100.0);

    // Build a 1-2 sentence plain-language insight.
    final String rateLine = isArabic
        ? 'جمعت $collected (${rate.toStringAsFixed(0)}%)'
        : 'Collected $collected (${rate.toStringAsFixed(0)}%)';
    final String profitLine = isArabic
        ? (isLoss
            ? 'خسارة صافية: $profit'
            : 'ربح صافٍ: $profit')
        : (isLoss
            ? 'Net loss: $profit'
            : 'Net profit: $profit');
    final String revLine = isArabic
        ? 'إيرادات هذه الفترة: $revenue'
        : 'Revenue this period: $revenue';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.brandBlue.withValues(alpha: isDark ? 0.22 : 0.10),
            AppColors.brandTeal.withValues(alpha: isDark ? 0.18 : 0.07),
            AppColors.positive.withValues(alpha: isDark ? 0.14 : 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: AppColors.brand.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.brand.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.auto_awesome,
                    size: 16, color: AppColors.brand),
              ),
              const SizedBox(width: 10),
              Text(
                l.reportsInBriefTitle,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.brand,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            revLine,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            rateLine,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(
            profitLine,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color:
                      isLoss ? AppColors.negative : AppColors.positive,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
