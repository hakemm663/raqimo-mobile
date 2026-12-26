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

/// "Top customers" card. Each row opens the customer's detail page.
class ReportCustomersCard extends StatelessWidget {
  const ReportCustomersCard({
    required this.customersResult,
    required this.currencyCode,
    required this.onOpenCustomer,
    this.onRetry,
    super.key,
  });

  final CardData<List<TopCustomer>> customersResult;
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
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
            child: Row(
              children: <Widget>[
                const RqIconTile(
                    icon: Icons.people_outline_rounded,
                    color: AppColors.brandBlue,
                    size: 32),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(l.reportsTopCustomers,
                      style: AppTextStyles.bodyStrong),
                ),
              ],
            ),
          ),
          ..._buildContent(l, isDark),
        ],
      ),
    );
  }

  List<Widget> _buildContent(AppLocalizations l, bool isDark) =>
      switch (customersResult) {
        CardErr<List<TopCustomer>>() => <Widget>[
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
        CardOk<List<TopCustomer>>(:final data) when data.isEmpty => <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
              child: Text(l.reportsNoCustomerActivity,
                  style: AppTextStyles.caption.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary)),
            ),
          ],
        CardOk<List<TopCustomer>>(:final data) => <Widget>[
            for (int i = 0; i < data.length; i++) ...<Widget>[
              if (i > 0)
                Divider(
                    height: 1,
                    indent: AppSpacing.lg,
                    endIndent: AppSpacing.lg,
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder),
              _CustomerRow(
                customer: data[i],
                currencyCode: currencyCode,
                onTap: () => onOpenCustomer(data[i].customerId),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
          ],
      };
}

class _CustomerRow extends StatelessWidget {
  const _CustomerRow({
    required this.customer,
    required this.currencyCode,
    required this.onTap,
  });

  final TopCustomer customer;
  final String currencyCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final Color secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final bool hasOwed = customer.outstanding > 0.5;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(
          children: <Widget>[
            RqAvatar(name: customer.name, size: 36),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(customer.name,
                      style: AppTextStyles.bodyStrong.copyWith(color: primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  if (hasOwed) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      '${l.outstanding}: '
                      '${formatMoney(customer.outstanding, currencyCode: currencyCode)}',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.warning),
                      maxLines: 1,
                    ),
                  ] else ...<Widget>[
                    const SizedBox(height: 2),
                    Text(l.reportsFullyPaid,
                        style:
                            AppTextStyles.caption.copyWith(color: secondary)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              formatMoney(customer.total, currencyCode: currencyCode),
              style: AppTextStyles.bodyStrong.copyWith(color: primary),
              textDirection: TextDirection.ltr,
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(Icons.chevron_right_rounded, size: 18, color: secondary),
          ],
        ),
      ),
    );
  }
}
