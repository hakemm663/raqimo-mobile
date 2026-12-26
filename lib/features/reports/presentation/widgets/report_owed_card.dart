import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/rq_avatar.dart';
import '../../../../core/ui/rq_card.dart';
import '../../../../core/ui/rq_icon_tile.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/report_summary.dart';
import '../cubit/reports_state.dart' show CardData, CardOk, CardErr;

/// "Who owes you" card: top debtors, worst first. Each row opens the customer.
/// [onOpenCustomer] navigates to CustomerDetailPage.
class ReportOwedCard extends StatelessWidget {
  const ReportOwedCard({
    required this.debtorsResult,
    required this.currencyCode,
    required this.onOpenCustomer,
    this.onRetry,
    super.key,
  });

  final CardData<List<TopDebtor>> debtorsResult;
  final String currencyCode;
  final void Function(String customerId) onOpenCustomer;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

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
                    icon: Icons.handshake_outlined,
                    color: AppColors.warning,
                    size: 32),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(l.reportsWhoOwesYou,
                      style: AppTextStyles.bodyStrong),
                ),
              ],
            ),
          ),
          // ── Content ─────────────────────────────────────────────────────
          ..._buildContent(context, l, isDark),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }

  List<Widget> _buildContent(
      BuildContext context, AppLocalizations l, bool isDark) {
    return switch (debtorsResult) {
      CardErr<List<TopDebtor>>() => <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(l.reportsPartLoadError,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.warning)),
                ),
                if (onRetry != null)
                  Flexible(child: TextButton(onPressed: onRetry, child: Text(l.retry))),
              ],
            ),
          ),
        ],
      CardOk<List<TopDebtor>>(:final data) when data.isEmpty => <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
            child: Text(l.reportsNoDebtors,
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.positive)),
          ),
        ],
      CardOk<List<TopDebtor>>(:final data) => <Widget>[
          for (int i = 0; i < data.length; i++) ...<Widget>[
            if (i > 0)
              Divider(
                  height: 1,
                  indent: AppSpacing.lg,
                  endIndent: AppSpacing.lg,
                  color: isDark
                      ? AppColors.darkBorder
                      : AppColors.lightBorder),
            _DebtorRow(
              debtor: data[i],
              currencyCode: currencyCode,
              onTap: () => onOpenCustomer(data[i].customerId),
            ),
          ],
        ],
    };
  }
}

class _DebtorRow extends StatelessWidget {
  const _DebtorRow({
    required this.debtor,
    required this.currencyCode,
    required this.onTap,
  });

  final TopDebtor debtor;
  final String currencyCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final String subtitle = debtor.isLate
        ? l.reportsDaysLate(debtor.oldestOverdueDays)
        : l.reportsNotLate;

    final Color subtitleColor = debtor.isLate
        ? AppColors.warning
        : isDark
            ? AppColors.darkTextSecondary
            : AppColors.lightTextSecondary;

    final Color primary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(
          children: <Widget>[
            RqAvatar(name: debtor.name, size: 36),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(debtor.name,
                      style: AppTextStyles.bodyStrong.copyWith(color: primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style:
                          AppTextStyles.caption.copyWith(color: subtitleColor),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              formatMoney(debtor.outstanding, currencyCode: currencyCode),
              style: AppTextStyles.bodyStrong.copyWith(color: primary),
              textDirection: TextDirection.ltr,
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
