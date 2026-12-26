import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/decisions_report.dart';
import '../../domain/month_comparison.dart';
import '../cubit/reports_state.dart' show CardData, CardOk;
import 'report_card.dart';

/// The last six months side by side, whatever the period. Touch one to read
/// what came in, went out and was left.
class MonthByMonthCard extends StatelessWidget {
  const MonthByMonthCard({required this.result, required this.currencyCode, required this.onRetry, super.key});
  final CardData<List<CashFlowPoint>> result;
  final String currencyCode;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final DateTime today = DateTime.now();
    String money(double v) => formatMoney(v, currencyCode: currencyCode);
    final List<CashFlowPoint> months = switch (result) {
      CardOk<List<CashFlowPoint>>(:final List<CashFlowPoint> data) => lastSixMonths(data, today),
      _ => const <CashFlowPoint>[],
    };
    final CashFlowPoint? best = bestMonth(months, today);
    return ReportCard<List<CashFlowPoint>>(
      title: l.reportsMonthByMonth,
      note: best == null ? null : l.reportsBestMonth(formatMonth(best.month), money(best.left)),
      icon: Icons.bar_chart_rounded,
      color: AppColors.brandBlue,
      result: result,
      empty: l.reviewNoMoney,
      onRetry: onRetry,
      body: (_) => months.isEmpty
          ? null
          : RqChart(
              summary: l.reportsMonthByMonth,
              labels: <String>[for (final CashFlowPoint m in months) formatMonthAbbr(m.month)],
              titles: <String>[for (final CashFlowPoint m in months) formatMonth(m.month)],
              notes: <String>[for (final CashFlowPoint m in months) '${l.reportsLeft} ${isolateText(money(m.left))}'],
              format: money,
              series: <RqChartSeries>[
                RqChartSeries(
                    label: l.reportsReceivedLabel,
                    color: AppColors.moneyIn,
                    values: <double>[for (final CashFlowPoint m in months) m.moneyIn]),
                RqChartSeries(
                    label: l.reportsCostsLabel,
                    color: AppColors.moneyOut,
                    values: <double>[for (final CashFlowPoint m in months) m.moneyOut]),
              ],
            ),
    );
  }
}
