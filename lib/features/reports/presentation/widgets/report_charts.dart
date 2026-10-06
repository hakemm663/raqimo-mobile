import 'dart:math' show log, ln10, pow;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../domain/entities/report_summary.dart';

/// Money-in vs money-out grouped bar chart.
///
/// Green bars = money received (income); red bars = expenses.
/// Matches the web "Money in vs money out" grouped-columns design.
class ReportSeriesChart extends StatelessWidget {
  const ReportSeriesChart({required this.series, super.key});

  final List<TrendDataPoint> series;

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    if (series.isEmpty) {
      return _ChartEmpty(
          message: isAr ? 'لا نشاط في هذه الفترة بعد' : 'No activity in this period yet');
    }

    // Compute max for Y axis — clamp values >= 0 (negative is a data anomaly).
    final double maxVal = series.fold<double>(
      0,
      (double m, TrendDataPoint p) =>
          <double>[m, p.income.clamp(0.0, double.infinity), p.expense.clamp(0.0, double.infinity)]
              .reduce((double a, double b) => a > b ? a : b),
    );
    // Round up to a clean ceiling so bars never hit the top line.
    final double yMax = _niceMax(maxVal);

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    // Adaptive bar width: wider for fewer buckets, narrower for many.
    final double barW = series.length <= 3
        ? 18
        : series.length <= 6
            ? 13
            : 9;
    // Gap between the two rods within a bucket, and between buckets.
    const double innerGap = 2; // green↔red gap inside a bucket
    // groupsSpace is handled by fl_chart automatically based on the chart width.

    final Color gridLine = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.07);

    // Grouped bars: each period bucket is one group with two rods.
    final List<BarChartGroupData> groups = <BarChartGroupData>[
      for (int i = 0; i < series.length; i++)
        BarChartGroupData(
          x: i,
          barsSpace: innerGap,
          barRods: <BarChartRodData>[
            BarChartRodData(
              toY: series[i].income.clamp(0.0, double.infinity),
              color: AppColors.positive,
              width: barW,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
            ),
            BarChartRodData(
              toY: series[i].expense.clamp(0.0, double.infinity),
              color: AppColors.negative,
              width: barW,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
            ),
          ],
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // ── Legend ──────────────────────────────────────────────────────────
        Row(
          children: <Widget>[
            const _LegendDot(color: AppColors.positive),
            const SizedBox(width: 5),
            Text(isAr ? 'مُستلَم' : 'Received',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(width: 16),
            const _LegendDot(color: AppColors.negative),
            const SizedBox(width: 5),
            Text(isAr ? 'مصروفات' : 'Expenses',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 240,
          child: BarChart(
            BarChartData(
              maxY: yMax,
              minY: 0,
              alignment: BarChartAlignment.spaceAround,
              groupsSpace: series.length <= 4 ? 16 : series.length <= 7 ? 10 : 6,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: yMax / 4,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: gridLine,
                  strokeWidth: 1,
                  dashArray: <int>[4, 4],
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 48,
                    interval: yMax / 4,
                    getTitlesWidget: (double v, TitleMeta meta) {
                      // Skip the max label to avoid overlap with the top of the chart.
                      if (v >= meta.max) return const SizedBox.shrink();
                      final Color labelColor = isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary;
                      return Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Text(
                            _shortAmount(v),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontSize: 10, color: labelColor),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    getTitlesWidget: (double v, TitleMeta meta) {
                      final int idx = v.toInt();
                      if (idx < 0 || idx >= series.length) {
                        return const SizedBox.shrink();
                      }

                      // Decide label format based on time granularity.
                      // Single-month view → show day numbers at a sensible step.
                      // Multi-month view  → show month abbr once per month.
                      final bool singleMonth = series.length > 1 &&
                          series.first.date.year == series.last.date.year &&
                          series.first.date.month == series.last.date.month;

                      String lbl;
                      if (singleMonth) {
                        // Show day numbers every 5 days (or step scaled to length)
                        // so labels are sparse enough not to overlap.
                        final int step = series.length <= 8
                            ? 2
                            : series.length <= 15
                                ? 4
                                : 5;
                        if (idx % step != 0) return const SizedBox.shrink();
                        lbl = series[idx].date.day.toString();
                      } else {
                        // Multi-month: label only the first bucket of each new month.
                        if (idx > 0 &&
                            series[idx].date.month ==
                                series[idx - 1].date.month &&
                            series[idx].date.year ==
                                series[idx - 1].date.year) {
                          return const SizedBox.shrink();
                        }
                        lbl = DateFormat('MMM', isAr ? 'ar' : 'en')
                            .format(series[idx].date);
                      }

                      final Color labelColor = isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary;
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          lbl,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontSize: 10,
                                color: labelColor,
                              ),
                        ),
                      );
                    },
                  ),
                ),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              barGroups: groups,
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => isDark
                      ? AppColors.darkSurfaceElevated
                      : AppColors.lightSurface,
                  tooltipRoundedRadius: 10,
                  getTooltipItem: (BarChartGroupData group, int groupIndex,
                      BarChartRodData rod, int rodIndex) {
                    final bool isIncome = rodIndex == 0;
                    final String label = isAr
                        ? (isIncome ? 'مُستلَم' : 'مصروفات')
                        : (isIncome ? 'Received' : 'Expenses');
                    final Color valueColor = isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary;
                    return BarTooltipItem(
                      '$label\n',
                      TextStyle(
                        color: isIncome ? AppColors.positive : AppColors.negative,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                      children: <TextSpan>[
                        TextSpan(
                          text: _shortAmount(rod.toY),
                          style: TextStyle(
                            color: valueColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            swapAnimationDuration: const Duration(milliseconds: 650),
            swapAnimationCurve: Curves.easeOutCubic,
          ),
        ),
      ],
    );
  }

  /// Round up to a "nice" max that keeps bars filling at least 75% of height.
  ///
  /// Uses a [1, 2, 2.5, 5, 10] × 10^n grid so bars never look tiny.
  /// Example: maxVal=8 000 → yMax=10 000 (bars fill 80 %).
  static double _niceMax(double rawMax) {
    if (rawMax == 0) return 100;
    final double inflated = rawMax * 1.2;
    // Magnitude one order below inflated so the multipliers 2.5/5 stay fine.
    final double mag = pow(10, (log(inflated) / ln10).floor()).toDouble();
    final double step4 = inflated / 4; // desired interval
    for (final double m in <double>[1.0, 2.0, 2.5, 5.0, 10.0]) {
      final double candidate = m * mag;
      if (candidate >= step4) return candidate * 4;
    }
    return (inflated * 1.05).ceilToDouble();
  }

  /// Convert a raw amount to a compact label: 1200 → "1.2k", 15000 → "15k".
  static String _shortAmount(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(v >= 10000 ? 0 : 1)}k';
    return v.toStringAsFixed(0);
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
    );
  }
}

/// Donut breakdown of expenses by category with a side legend. Animates the
/// arcs on data change.
class ExpenseCategoryDonut extends StatelessWidget {
  const ExpenseCategoryDonut({
    required this.categories,
    this.currencyCode = 'EGP',
    super.key,
  });

  final List<ExpenseByCategory> categories;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const _ChartEmpty(message: 'No expenses in this period');
    }

    final double total =
        categories.fold<double>(0, (double s, ExpenseByCategory c) => s + c.total);

    return Row(
      children: <Widget>[
        SizedBox(
          width: 130,
          height: 130,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 38,
              sections: <PieChartSectionData>[
                for (int i = 0; i < categories.length; i++)
                  PieChartSectionData(
                    value: categories[i].total,
                    color: AppColors
                        .chartPalette[i % AppColors.chartPalette.length],
                    title: '',
                    radius: 22,
                  ),
              ],
            ),
            swapAnimationDuration: const Duration(milliseconds: 650),
            swapAnimationCurve: Curves.easeOutCubic,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int i = 0; i < categories.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.chartPalette[
                              i % AppColors.chartPalette.length],
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          categories[i].category,
                          style: Theme.of(context).textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        total == 0
                            ? '0%'
                            : '${(categories[i].total / total * 100).round()}%',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Horizontal, animated bars for receivables aging buckets.
class AgingBars extends StatelessWidget {
  const AgingBars({required this.buckets, this.currencyCode = 'EGP', super.key});

  final List<AgingBucket> buckets;
  final String currencyCode;

  /// Maps raw backend bucket keys to human-readable labels.
  /// Falls back to the raw value when the key is unknown.
  static String _humanLabel(String raw) => switch (raw.toLowerCase()) {
        'not_due' || 'current' => 'Not yet due',
        '1_30' || '0_30' => 'Up to 30 days overdue',
        '31_60' || '30_60' => '31 – 60 days overdue',
        '61_90' || '60_90' => '61 – 90 days overdue',
        '91_plus' || '90_plus' || '91+' || '90+' => 'Over 90 days overdue',
        _ => raw,
      };

  @override
  Widget build(BuildContext context) {
    if (buckets.isEmpty) {
      return const _ChartEmpty(message: 'Nothing outstanding — all clear');
    }
    final double max = buckets.fold<double>(
        0, (double m, AgingBucket b) => b.total > m ? b.total : m);

    return Column(
      children: <Widget>[
        for (int i = 0; i < buckets.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(_humanLabel(buckets[i].label),
                          style: Theme.of(context).textTheme.bodySmall),
                    ),
                    Text(
                      formatMoney(buckets[i].total,
                          currencyCode: currencyCode),
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                        begin: 0, end: max == 0 ? 0 : buckets[i].total / max),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (BuildContext context, double f, _) =>
                        LinearProgressIndicator(
                      value: f,
                      minHeight: 8,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.06),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.chartPalette[i % AppColors.chartPalette.length],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ChartEmpty extends StatelessWidget {
  const _ChartEmpty({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: Center(
        child: Text(message, style: Theme.of(context).textTheme.bodySmall),
      ),
    );
  }
}
