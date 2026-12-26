import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/domain/entities/home_summary.dart';
import '../../../home/domain/entities/home_trend.dart';
import '../cubit/reports_state.dart';
import 'report_card.dart';

/// Received, costs and cash left against the period before. A month or 30 days
/// is drawn day by day as running totals; a quarter or a year month by month.
class ReportMoneyCard extends StatelessWidget {
  const ReportMoneyCard(
      {required this.result, required this.period, required this.currencyCode, required this.onRetry, super.key});
  final CardData<HomeSummary> result;
  final ReportsPeriod period;
  final String currencyCode;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return ReportCard<HomeSummary>(
      title: l.repYourMoney,
      icon: Icons.account_balance_wallet_outlined,
      color: AppColors.brandTeal,
      result: result,
      empty: l.repNoMoney,
      onRetry: onRetry,
      body: (HomeSummary s) {
        final Widget? chart = _chart(l, s);
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            _Figure(l.ownerStatReceived, s.collected, s.collectedChangePct, currencyCode),
            const SizedBox(width: AppSpacing.sm),
            _Figure(l.ownerStatCosts, s.expenses, s.expensesChangePct, currencyCode, moreIsGood: false),
            const SizedBox(width: AppSpacing.sm),
            _Figure(l.ownerStatCashLeft, s.netProfit, s.netProfitChangePct, currencyCode),
          ]),
          const SizedBox(height: AppSpacing.lg),
          chart ?? Text(l.repNoMoney, style: AppTextStyles.caption),
        ]);
      },
    );
  }

  Widget? _chart(AppLocalizations l, HomeSummary s) {
    if (!s.trend.any((TrendPoint p) => p.income != 0 || p.expenses != 0)) return null;
    final bool monthly = period == ReportsPeriod.quarter || period == ReportsPeriod.year;
    final List<TrendPoint> trend = monthly ? byMonth(s.trend) : s.trend;
    final List<SoFarPoint> total = soFar(trend);
    String money(double v) => formatMoney(v, currencyCode: currencyCode);
    return RqChart(
      key: ValueKey<ReportsPeriod>(period),
      summary: l.repYourMoney,
      labels: <String>[for (final SoFarPoint p in total) monthly ? formatMonthAbbr(p.date) : formatDayMonth(p.date)],
      titles: <String>[for (final SoFarPoint p in total) monthly ? formatMonth(p.date) : formatDate(p.date)],
      format: money,
      series: monthly
          ? <RqChartSeries>[
              RqChartSeries(
                  label: l.ownerStatReceived,
                  color: AppColors.moneyIn,
                  values: <double>[for (final TrendPoint p in trend) p.income]),
              RqChartSeries(
                  label: l.ownerStatCosts,
                  color: AppColors.moneyOut,
                  values: <double>[for (final TrendPoint p in trend) p.expenses]),
              RqChartSeries(
                  label: l.repLeftSoFar,
                  kind: RqChartKind.line,
                  values: <double>[for (final SoFarPoint p in total) p.cashSoFar]),
            ]
          : <RqChartSeries>[
              RqChartSeries(
                  label: l.repReceivedSoFar,
                  kind: RqChartKind.area,
                  color: AppColors.moneyIn,
                  values: <double>[for (final SoFarPoint p in total) p.incomeSoFar]),
              RqChartSeries(
                  label: l.repCostsSoFar,
                  kind: RqChartKind.area,
                  color: AppColors.moneyOut,
                  values: <double>[for (final SoFarPoint p in total) p.expensesSoFar]),
            ],
      notes: monthly
          ? null
          : <String>[for (final SoFarPoint p in total) '${l.ownerStatCashLeft} ${isolateText(money(p.cashSoFar))}'],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value, this.change, this.currency, {this.moreIsGood = true});
  final String label;
  final double value;

  /// Null when the period before had nothing to compare with.
  final double? change;
  final String currency;
  final bool moreIsGood;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color soft = dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final int? pct = change?.round();
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(label, style: AppTextStyles.caption.copyWith(color: soft), maxLines: 1, overflow: TextOverflow.ellipsis),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: RqCountUp(
            value: value,
            builder: (_, double v) => Text(formatMoney(v, currencyCode: currency), style: AppTextStyles.bodyStrong),
          ),
        ),
        if (pct != null)
          Text(
            pct == 0
                ? l.repSameAsBefore
                : pct > 0
                    ? l.repMoreThanBefore(formatPercent(pct))
                    : l.repLessThanBefore(formatPercent(-pct)),
            style: AppTextStyles.caption.copyWith(
                color: pct == 0
                    ? soft
                    : (pct > 0) == moreIsGood
                        ? AppColors.positive.ink(context)
                        : AppColors.warning.ink(context)),
          ),
      ]),
    );
  }
}
