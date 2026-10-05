import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../domain/entities/report_summary.dart';

/// Income vs expenses over the period — two smooth, gradient-filled lines
/// that animate in when data changes. No axis clutter; the shape is the story.
class ReportSeriesChart extends StatelessWidget {
  const ReportSeriesChart({required this.series, super.key});

  final List<TrendDataPoint> series;

  @override
  Widget build(BuildContext context) {
    if (series.isEmpty) {
      return const _ChartEmpty(message: 'No activity in this period yet');
    }

    // Clamp both series to >= 0 so the line never overshoots below the
    // x-axis. Negative income/expense values are a data anomaly; the chart
    // must not suggest a magnitude that makes no sense visually.
    final List<FlSpot> income = <FlSpot>[
      for (int i = 0; i < series.length; i++)
        FlSpot(i.toDouble(), series[i].income.clamp(0.0, double.infinity)),
    ];
    final List<FlSpot> expense = <FlSpot>[
      for (int i = 0; i < series.length; i++)
        FlSpot(i.toDouble(), series[i].expense.clamp(0.0, double.infinity)),
    ];

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: true),
          lineBarsData: <LineChartBarData>[
            _line(income, AppColors.positive),
            _line(expense, AppColors.negative),
          ],
        ),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  LineChartBarData _line(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots,
      isCurved: false,
      color: color,
      barWidth: 3,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            color.withValues(alpha: 0.22),
            color.withValues(alpha: 0),
          ],
        ),
      ),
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
