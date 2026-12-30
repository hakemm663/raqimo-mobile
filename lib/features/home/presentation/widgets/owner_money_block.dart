import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/home_summary.dart';
import '../../domain/entities/home_trend.dart';
import '../cubit/owner_home_cubit.dart';

/// Block "Your money": a period switch, then one gradient card (Cash left large,
/// Received and Costs; tapping it opens Reports), then the running-total chart
/// in a plain card so its blue/amber stay readable. The chart uses the `trend`
/// returned by the same GET /reports/home call — no second request. Nothing is
/// computed in Dart beyond the running totals (soFar, domain + tested).
class OwnerMoneyBlock extends StatelessWidget {
  const OwnerMoneyBlock({required this.currencyCode, super.key});
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocBuilder<OwnerHomeCubit, OwnerHomeState>(
      buildWhen: (OwnerHomeState a, OwnerHomeState b) => a.money != b.money || a.period != b.period,
      builder: (BuildContext context, OwnerHomeState state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _PeriodSwitch(selected: state.period),
            const SizedBox(height: AppSpacing.md),
            switch (state.money) {
              SectionLoading<HomeSummary>() =>
                const RqCard(child: SizedBox(height: 150, child: RqSkeletonList(lines: 4))),
              SectionOffline<HomeSummary>() => RqErrorState.offline(
                  title: l.offlineStateTitle,
                  message: l.offlineStateBody,
                  retryLabel: l.retry,
                  onRetry: () => context.read<OwnerHomeCubit>().load()),
              SectionError<HomeSummary>(:final String message) => RqErrorState(
                  title: l.ownerSectionErrorTitle,
                  message: message,
                  retryLabel: l.retry,
                  onRetry: () => context.read<OwnerHomeCubit>().load()),
              SectionEmpty<HomeSummary>() => const SizedBox.shrink(),
              SectionData<HomeSummary>(:final HomeSummary data) => Column(
                  children: <Widget>[
                    // The one gradient card: Cash left large, a white running
                    // line, then Received and Costs; tapping it opens Reports.
                    // The headline counts up once on first paint (off when
                    // reduced motion is on; later changes appear at once).
                    RqCountUp(
                      value: data.netProfit,
                      builder: (BuildContext context, double v) => RqHeroCard(
                        label: l.ownerStatCashLeft,
                        amount: formatMoney(v, currencyCode: currencyCode),
                        onTap: () => context.push('/reports'),
                        subValues: <RqHeroSubValue>[
                          RqHeroSubValue(
                              label: l.ownerStatReceived,
                              value: formatMoney(data.collected, currencyCode: currencyCode)),
                          RqHeroSubValue(
                              label: l.ownerStatCosts, value: formatMoney(data.expenses, currencyCode: currencyCode)),
                        ],
                        child: data.trend.length > 1 ? _HeroSparkline(points: soFar(data.trend)) : null,
                      ),
                    ),
                    if (data.trend.length > 1) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      _ChartCard(summary: data, currencyCode: currencyCode),
                    ],
                  ],
                ),
            },
          ],
        );
      },
    );
  }
}

class _PeriodSwitch extends StatelessWidget {
  const _PeriodSwitch({required this.selected});
  final MoneyPeriod selected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    String label(MoneyPeriod p) => switch (p) {
          MoneyPeriod.month => l.ownerSegMonth,
          MoneyPeriod.days30 => l.ownerSeg30d,
          MoneyPeriod.quarter => l.ownerSegQuarter,
          MoneyPeriod.ytd => l.ownerSegYear,
        };
    return RqSegmented(
      segments: <String>[for (final MoneyPeriod p in MoneyPeriod.values) label(p)],
      index: selected.index,
      onChanged: (int i) => context.read<OwnerHomeCubit>().setPeriod(MoneyPeriod.values[i]),
    );
  }
}

/// The white "cash so far" running line that sits on the gradient hero card.
class _HeroSparkline extends StatelessWidget {
  const _HeroSparkline({required this.points});
  final List<SoFarPoint> points;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      width: double.infinity,
      child: CustomPaint(
          painter: _SparkPainter(
        points.map((SoFarPoint p) => p.cashSoFar).toList(growable: false),
        // Time runs the way the chart under it does.
        rtl: Directionality.of(context) == TextDirection.rtl,
      )),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.values, {required this.rtl});
  final List<double> values;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final double min = values.reduce((double a, double b) => a < b ? a : b);
    final double max = values.reduce((double a, double b) => a > b ? a : b);
    final double span = max == min ? 1 : max - min;
    double x(int i) => size.width * (rtl ? values.length - 1 - i : i) / (values.length - 1);
    double y(double v) => size.height - ((v - min) / span) * size.height;

    final Path line = Path()..moveTo(0, y(values.first));
    for (int i = 1; i < values.length; i++) {
      line.lineTo(x(i), y(values[i]));
    }
    final Path fill = Path.from(line)
      ..lineTo(x(values.length - 1), size.height)
      ..lineTo(x(0), size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = Colors.white.withValues(alpha: 0.18));
    canvas.drawPath(
      line,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.values != values || old.rtl != rtl;
}

/// What came in and went out so far, day after day. Touch it to read a day.
class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.summary, required this.currencyCode});
  final HomeSummary summary;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<SoFarPoint> pts = soFar(summary.trend);
    return RqCard(
      child: RqChart(
        summary: '${l.ownerChartIn}, ${l.ownerChartOut}',
        labels: <String>[for (final SoFarPoint p in pts) formatDayMonth(p.date)],
        titles: <String>[for (final SoFarPoint p in pts) formatDate(p.date)],
        format: (double v) => formatMoney(v, currencyCode: currencyCode),
        series: <RqChartSeries>[
          RqChartSeries(
              label: l.ownerChartIn,
              kind: RqChartKind.area,
              color: AppColors.moneyIn,
              values: <double>[for (final SoFarPoint p in pts) p.incomeSoFar]),
          RqChartSeries(
              label: l.ownerChartOut,
              kind: RqChartKind.area,
              color: AppColors.moneyOut,
              values: <double>[for (final SoFarPoint p in pts) p.expensesSoFar]),
        ],
      ),
    );
  }
}
