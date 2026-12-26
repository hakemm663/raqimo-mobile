import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/rq_card.dart';
import '../../../../core/ui/rq_icon_tile.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/decisions_report.dart';

/// "Needs a decision" card: shows the top ranked actions from
/// GET /reports/decisions. Each row opens the relevant record via
/// [onOpenDecision].
class ReportDecisionsCard extends StatelessWidget {
  const ReportDecisionsCard({
    required this.report,
    required this.currencyCode,
    required this.onOpenDecision,
    this.onRetry,
    super.key,
  });

  final DecisionsReport? report; // null = error
  final String currencyCode;
  final void Function(Decision decision) onOpenDecision;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final String lang = Localizations.localeOf(context).languageCode;

    if (report == null) {
      return RqCard(
        padding: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(l.reportsWhatNeedsDecision,
                  style: AppTextStyles.bodyStrong),
              const SizedBox(height: AppSpacing.sm),
              Text(l.reportsPartLoadError,
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.warning)),
              if (onRetry != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: onRetry,
                  child: Text(l.reportsDecisionRetry),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final List<Decision> items = report!.decisions;

    return RqCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          // ── Header ──────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
            child: Row(
              children: <Widget>[
                const RqIconTile(
                    icon: Icons.lightbulb_outline_rounded,
                    color: AppColors.brandBlue,
                    size: 32),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(l.reportsWhatNeedsDecision,
                      style: AppTextStyles.bodyStrong),
                ),
              ],
            ),
          ),

          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
              child: Text(l.reportsDecisionsEmpty,
                  style: AppTextStyles.caption.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary)),
            )
          else
            for (int i = 0; i < items.length && i < 4; i++) ...<Widget>[
              if (i > 0)
                Divider(
                    indent: AppSpacing.lg,
                    endIndent: AppSpacing.lg,
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              _DecisionRow(
                decision: items[i],
                currencyCode: currencyCode,
                lang: lang,
                onTap: () => onOpenDecision(items[i]),
              ),
            ],
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

class _DecisionRow extends StatelessWidget {
  const _DecisionRow({
    required this.decision,
    required this.currencyCode,
    required this.lang,
    required this.onTap,
  });

  final Decision decision;
  final String currencyCode;
  final String lang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final Color iconColor =
        decision.isUrgent ? AppColors.warning : AppColors.brandBlue;
    final IconData iconData = decision.isUrgent
        ? Icons.warning_amber_rounded
        : Icons.info_outline_rounded;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        child: Row(
          children: <Widget>[
            Icon(iconData, color: iconColor, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    decision.title.forLanguage(lang),
                    style: AppTextStyles.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${formatMoney(decision.amount, currencyCode: currencyCode)}'
                    ' — ${decision.amountMeans.forLanguage(lang)}',
                    style: AppTextStyles.caption.copyWith(color: secondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(Icons.chevron_right_rounded, color: secondary, size: 18),
          ],
        ),
      ),
    );
  }
}
