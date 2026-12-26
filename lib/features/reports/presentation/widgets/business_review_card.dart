import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/business_review.dart';

/// Explains the period instead of repeating Home's amounts: what is kept of every 100,
/// what changed, and what to watch.
class BusinessReviewCard extends StatelessWidget {
  const BusinessReviewCard({
    required this.review,
    required this.periodLabel,
    required this.currencyCode,
    super.key,
  });

  final BusinessReview review;
  final String periodLabel;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Color soft = _soft(context);
    final int? kept = review.keptPercent;
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(children: <Widget>[
          Expanded(child: Text(l.reviewTitle, style: AppTextStyles.caption.copyWith(color: soft))),
          Text(periodLabel, style: AppTextStyles.caption.copyWith(color: soft)),
        ]),
        const SizedBox(height: AppSpacing.sm),
        Text(
          kept == null
              ? l.reviewNoMoney
              : kept < 0
                  ? l.reviewSpentAll
                  : l.reviewKept(kept),
          style: AppTextStyles.title,
        ),
        if (kept != null && kept >= 0) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          _SplitBar(kept: kept.clamp(0, 100)),
        ],
        for (final ReviewFinding f in review.findings) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          _Finding(finding: f, currencyCode: currencyCode),
        ],
        if (review.findings.any((ReviewFinding f) => f is ReceivedChanged || f is CostsChanged)) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          Text(l.reviewFootnote, style: AppTextStyles.caption.copyWith(color: soft)),
        ],
      ]),
    );
  }
}

Color _soft(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

/// Every 100 received, split into what stayed and what was spent.
class _SplitBar extends StatelessWidget {
  const _SplitBar({required this.kept});
  final int kept;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle label = AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600);
    return Column(children: <Widget>[
      ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: SizedBox(
            height: 14,
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
              if (kept > 0) Expanded(flex: kept, child: const ColoredBox(color: AppColors.brandTeal)),
              if (kept > 0 && kept < 100) const SizedBox(width: 3),
              if (kept < 100) Expanded(flex: 100 - kept, child: const ColoredBox(color: AppColors.warning)),
            ]),
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      SizedBox(
        width: double.infinity,
        child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: AppSpacing.md, children: <Widget>[
          Text(l.reviewKeptPart(kept), style: label.copyWith(color: AppColors.brandTeal.ink(context))),
          Text(l.reviewCostPart(100 - kept), style: label.copyWith(color: AppColors.warning.ink(context))),
        ]),
      ),
    ]);
  }
}

class _Finding extends StatelessWidget {
  const _Finding({required this.finding, required this.currencyCode});
  final ReviewFinding finding;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    String money(double v) => formatMoney(v, currencyCode: currencyCode);
    final (IconData icon, Color color, String title, String why) = switch (finding) {
      ReceivedChanged(:final int percent, :final double now, :final double before) => (
          percent < 0 ? Icons.trending_down_rounded : Icons.trending_up_rounded,
          percent < 0 ? AppColors.warning : AppColors.brandBlue,
          percent == 0
              ? l.reviewReceivedSame
              : percent > 0
                  ? l.reviewReceivedUp(formatPercent(percent))
                  : l.reviewReceivedDown(formatPercent(-percent)),
          l.reviewNowBefore(money(now), money(before)),
        ),
      CostsChanged(:final int percent, :final double now, :final double before) => (
          Icons.payments_outlined,
          percent > 0 ? AppColors.warning : AppColors.positive,
          percent == 0
              ? l.reviewCostsSame
              : percent > 0
                  ? l.reviewCostsUp(formatPercent(percent))
                  : l.reviewCostsDown(formatPercent(-percent)),
          l.reviewNowBefore(money(now), money(before)),
        ),
      BiggestCost(:final String category, :final double amount, :final int percent) => (
          Icons.pie_chart_outline_rounded,
          AppColors.warning,
          l.reviewBiggestCost(isolateText(category)),
          '${money(amount)} · ${l.reviewOfCosts(formatPercent(percent))}',
        ),
      BillsPaid(:final int percent, :final double stillOwed, :final bool isGood) => (
          Icons.receipt_long_outlined,
          isGood ? AppColors.positive : AppColors.warning,
          l.reviewPaidShare(formatPercent(percent)),
          stillOwed > 0 ? l.reportsOutstandingSentence(money(stillOwed)) : l.reportsNoDebtors,
        ),
    };
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      RqIconTile(color: color, icon: icon, size: 40),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(title, style: AppTextStyles.bodyStrong),
          const SizedBox(height: 2),
          Text(why, style: AppTextStyles.caption.copyWith(color: _soft(context))),
        ]),
      ),
    ]);
  }
}
