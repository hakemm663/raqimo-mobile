import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/dashboard_summary.dart';

/// The "Income vs Expenses" trend line from the mockup. Two series, no
/// axis clutter — the shape of the lines is the point, not precise reads.
class IncomeExpenseChart extends StatelessWidget {
  const IncomeExpenseChart({required this.trend, super.key});

  final List<TrendPoint> trend;

  @override
  Widget build(BuildContext context) {
    if (trend.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(child: Text('No data for this period yet')),
      );
    }

    final List<FlSpot> incomeSpots = <FlSpot>[
      for (int i = 0; i < trend.length; i++) FlSpot(i.toDouble(), trend[i].income),
    ];
    final List<FlSpot> expenseSpots = <FlSpot>[
      for (int i = 0; i < trend.length; i++) FlSpot(i.toDouble(), trend[i].expenses),
    ];

    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: true),
          lineBarsData: <LineChartBarData>[
            _line(incomeSpots, AppColors.positive),
            _line(expenseSpots, AppColors.negative),
          ],
        ),
      ),
    );
  }

  LineChartBarData _line(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: color,
      barWidth: 2.5,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(show: false),
    );
  }
}
