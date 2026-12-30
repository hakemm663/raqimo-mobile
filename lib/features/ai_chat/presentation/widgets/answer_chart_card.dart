import 'package:flutter/material.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../domain/entities/answer_chart.dart';
import '../../../../l10n/app_localizations.dart';
import 'chart_file_sheet.dart';

/// Bars under an answer: the name in full above each bar, the value beside it.
class AnswerChartCard extends StatelessWidget {
  const AnswerChartCard(this.chart, {super.key});
  final AnswerChart chart;

  /// Money in the currency of the business; other numbers count things.
  static String Function(double) format(AnswerChart chart) => chart.isMoney
      ? (double v) => formatMoney(v, currencyCode: getIt<BusinessContextCubit>().currencyCode)
      : formatNumber;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String Function(double) say = format(chart);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: RqCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          Row(children: <Widget>[
            Expanded(
              child: Semantics(header: true, child: Text(isolateText(chart.title), style: AppTextStyles.bodyStrong)),
            ),
            IconButton(
              tooltip: '${l.accShare}: ${chart.title}',
              icon: const Icon(Icons.ios_share_rounded, size: 20),
              onPressed: () => showChartFile(context, chart),
            ),
          ]),
          for (final ({String label, double value}) p in chart.points)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: AppSpacing.md,
                    children: <Widget>[
                      Text(isolateText(p.label), style: AppTextStyles.caption),
                      Text(say(p.value), style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ExcludeSemantics(child: _Bar(chart.share(p.value))),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar(this.share);
  final double share;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: share),
        duration: RqMotion.of(context, RqMotion.chart),
        curve: RqMotion.standard,
        builder: (_, double v, __) => Container(
          height: 8,
          alignment: AlignmentDirectional.centerStart,
          decoration: BoxDecoration(
            color: AppColors.brandTeal.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: FractionallySizedBox(
            widthFactor: v,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.brandTeal,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
          ),
        ),
      );
}
