import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../crm/domain/entities/crm.dart';
import '../../../crm/domain/entities/sales_overview.dart';
import '../../../crm/presentation/widgets/crm_labels.dart';
import '../cubit/reports_state.dart' show CardData;
import 'report_card.dart';

/// Different parts of one ring; none of them red.
const List<Color> kShareColors = <Color>[
  AppColors.brandBlue,
  AppColors.positive,
  AppColors.moneyOut,
  AppColors.brandTeal,
  AppColors.lightTextSecondary,
];

/// The money in each step of a sale.
class PipelineCard extends StatelessWidget {
  const PipelineCard({required this.result, required this.currencyCode, required this.onRetry, super.key});
  final CardData<SalesOverview> result;
  final String currencyCode;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return ReportCard<SalesOverview>(
      title: l.repPipeline,
      note: l.repAllTime,
      icon: Icons.trending_up_rounded,
      color: AppColors.brandBlue,
      result: result,
      empty: l.repNoDeals,
      onRetry: onRetry,
      body: (SalesOverview o) => !o.hasDeals
          ? null
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              RqChart(
                summary: l.repPipeline,
                legend: false,
                labels: <String>[for (final s in o.stages) stageLabel(l, s.stage)],
                notes: <String>[for (final s in o.stages) localDigits(l.repDeals(s.count))],
                format: (double v) => formatMoney(v, currencyCode: currencyCode),
                series: <RqChartSeries>[
                  RqChartSeries(
                    label: l.crmDealValue,
                    values: <double>[for (final s in o.stages) s.value],
                    color: AppColors.brandBlue,
                    colors: <Color>[
                      for (final s in o.stages)
                        s.stage == DealStage.negotiation || s.stage == DealStage.proposal
                            ? AppColors.brandTeal
                            : stageColor(s.stage),
                    ],
                  ),
                ],
              ),
              if (o.closingThisMonth > 0) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(localDigits(l.repClosing(o.closingThisMonth)), style: AppTextStyles.caption),
              ],
              TextButton(onPressed: () => context.push('/deals'), child: Text(l.repOpenPipeline)),
            ]),
    );
  }
}

/// Which channel brings the people, and what was won from them.
class BuyersCard extends StatelessWidget {
  const BuyersCard({required this.result, required this.currencyCode, required this.onRetry, super.key});
  final CardData<SalesOverview> result;
  final String currencyCode;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return ReportCard<SalesOverview>(
      title: l.repBuyers,
      note: l.repAllTime,
      icon: Icons.campaign_outlined,
      color: AppColors.brandTeal,
      result: result,
      empty: l.repNoSources,
      onRetry: onRetry,
      body: (SalesOverview o) {
        final int top = kShareColors.length - 1;
        final sources = o.sources.where((s) => s.people > 0).toList();
        if (sources.isEmpty) return null;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          RqDonut(
            totalLabel: l.repPeople,
            format: (double v) => formatNumber(v),
            shares: <RqShare>[
              for (int i = 0; i < sources.length && i < top; i++)
                (label: sourceLabel(l, sources[i].source), value: sources[i].people.toDouble(), color: kShareColors[i]),
              if (sources.length > top)
                (
                  label: l.reportsOther,
                  value: sources.skip(top).fold(0, (double t, s) => t + s.people),
                  color: kShareColors.last,
                ),
            ],
          ),
          if (o.wonFromSources > 0) ...<Widget>[
            const Divider(height: AppSpacing.xl),
            Row(children: <Widget>[
              Expanded(child: Text(l.repWonFrom, style: AppTextStyles.body)),
              Text(formatMoney(o.wonFromSources, currencyCode: currencyCode),
                  style: AppTextStyles.bodyStrong.copyWith(color: AppColors.positive.ink(context))),
            ]),
          ],
        ]);
      },
    );
  }
}
