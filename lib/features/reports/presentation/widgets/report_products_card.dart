import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/rq_card.dart';
import '../../../../core/ui/rq_icon_tile.dart';
import '../../../../core/ui/rq_status_badge.dart' show RqStatusBadge, RqStatusTone;
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/decisions_report.dart';
import '../cubit/reports_state.dart' show CardData, CardOk, CardErr, ReportsPeriod;

/// "Best products & services" card. Revenue and profit/margin from the
/// decisions payload. Each row opens the product detail page.
///
/// [onOpenProduct] receives the product ID when available. The products agent
/// is adding a product detail route — leave wiring to the coordinator. Until
/// that route exists, the callback navigates to the products list.
///
/// **Product profit ≠ cash left**: profit uses today's product cost and is
/// shown with a one-line note.
class ReportProductsCard extends StatelessWidget {
  const ReportProductsCard({
    required this.decisionsResult,
    required this.currencyCode,
    required this.period,
    required this.onOpenProduct,
    this.onRetry,
    super.key,
  });

  /// Full decisions payload — products come from here so we know the period.
  // ignore: unreachable_from_main
  final CardData<DecisionsReport> decisionsResult;
  final String currencyCode;

  /// The period currently shown. Used to label the card when products are
  /// derived from a dataset that may not match the selected period.
  final ReportsPeriod period;

  /// Called with the product's backend ID (may be null until the detail route
  /// exists). Coordinator: wire this to the product detail page.
  final ValueChanged<String> onOpenProduct;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final List<DecisionProduct>? products = switch (decisionsResult) {
      CardOk<DecisionsReport>(:final data) => data.products,
      CardErr<DecisionsReport>() => null,
    };

    return RqCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const RqIconTile(
                        icon: Icons.inventory_2_outlined,
                        color: AppColors.brandTeal,
                        size: 32),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(l.reportsBestProducts,
                          style: AppTextStyles.bodyStrong),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // Profit ≠ cash note (always visible per coordinator brief).
                Text(
                  l.reportsProfitNote,
                  style: AppTextStyles.caption.copyWith(color: secondary),
                ),
              ],
            ),
          ),
          ..._buildContent(context, l, isDark, secondary, products),
        ],
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context, AppLocalizations l,
      bool isDark, Color secondary, List<DecisionProduct>? products) {
    if (products == null) {
      return <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
          child: Row(
            children: <Widget>[
              Expanded(
                  child: Text(l.reportsPartLoadError,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.warning))),
              if (onRetry != null)
                Flexible(child: TextButton(onPressed: onRetry, child: Text(l.retry))),
            ],
          ),
        ),
      ];
    }
    if (products.isEmpty) {
      return <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
          child: Text(l.reportsNoProducts,
              style: AppTextStyles.caption.copyWith(color: secondary)),
        ),
      ];
    }
    return <Widget>[
      for (int i = 0; i < products.length; i++) ...<Widget>[
        if (i > 0)
          Divider(
              height: 1,
              indent: AppSpacing.lg,
              endIndent: AppSpacing.lg,
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        _ProductRow(
          product: products[i],
          currencyCode: currencyCode,
          // A line typed by hand on an invoice has no product page.
          onTap: switch (products[i].id) {
            final String id => () => onOpenProduct(id),
            null => null,
          },
        ),
      ],
      const SizedBox(height: AppSpacing.sm),
    ];
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.currencyCode,
    required this.onTap,
  });

  final DecisionProduct product;
  final String currencyCode;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final Color secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    // Margin badge tone: < 15% warn, < 25% neutral, >= 25% good.
    final double? margin = product.marginPct;
    final RqStatusTone marginTone = margin == null || margin < 15
            ? RqStatusTone.warning
            : margin < 25
                ? RqStatusTone.neutral
                : RqStatusTone.positive;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(
          children: <Widget>[
            // Coloured initial tile
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.brandTeal.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                product.name.isNotEmpty
                    ? product.name[0].toUpperCase()
                    : '?',
                style: AppTextStyles.bodyStrong
                    .copyWith(color: AppColors.brandTeal),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(product.name,
                      style: AppTextStyles.bodyStrong.copyWith(color: primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(
                    switch (product.profit) {
                      final double profit =>
                        '${l.reportsProfit}: ${formatMoney(profit, currencyCode: currencyCode)}',
                      null => l.reportsNoCost,
                    },
                    style: AppTextStyles.caption.copyWith(color: secondary),
                    maxLines: 1,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  formatMoney(product.revenue, currencyCode: currencyCode),
                  style: AppTextStyles.bodyStrong.copyWith(color: primary),
                  textDirection: TextDirection.ltr,
                ),
                if (margin != null) ...<Widget>[
                  const SizedBox(height: 2),
                  RqStatusBadge(
                    label: '${margin.round()}%',
                    tone: marginTone,
                  ),
                ],
              ],
            ),
            const SizedBox(width: AppSpacing.xs),
            if (onTap != null)
              Icon(Icons.chevron_right_rounded, size: 18, color: secondary)
            else
              const SizedBox(width: 18),
          ],
        ),
      ),
    );
  }
}
