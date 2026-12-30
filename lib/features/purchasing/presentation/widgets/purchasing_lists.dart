import 'package:flutter/material.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/purchasing.dart';
import 'purchase_text.dart';

/// One thing that runs out: how long it lasts as a line that empties.
class SuggestionCard extends StatelessWidget {
  const SuggestionCard(this.suggestion, {this.onOrder, super.key});
  final BuySuggestion suggestion;
  final VoidCallback? onOrder;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final BuySuggestion s = suggestion;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    final double? days = s.daysLeft;
    final Color color = s.isLate ? AppColors.warning : AppColors.brandTeal;
    final double? cost = s.unitCost;
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            Text(isolateText(s.name), style: AppTextStyles.bodyStrong),
            if (days != null)
              RqStatusBadge(
                label: days < 1 ? l.buyToday : l.buyDays(days.floor(), formatNumber(days.floor())),
                tone: s.isLate ? RqStatusTone.warning : RqStatusTone.info,
              ),
          ],
        ),
        if (days != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: (days / (s.leadDays + 14)).clamp(0.03, 1),
              minHeight: 6,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Text('${l.buyFree(formatNumber(s.free))} · ${paceText(l, s.perDay)}', style: small),
        if (s.onOrder > 0) Text(l.buyOnOrder(formatNumber(s.onOrder)), style: small),
        Text(
          s.supplierName == null ? l.buyNoSupplier : l.buyFrom(isolateText(s.supplierName!), formatNumber(s.leadDays)),
          style: small,
        ),
        if (onOrder != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          RqButton.secondary(
            label: <String>[
              l.buyPrepare(formatNumber(s.quantity)),
              if (cost != null && cost > 0)
                formatMoney(cost * s.quantity, currencyCode: getIt<BusinessContextCubit>().currencyCode),
            ].join(' · '),
            icon: Icons.add_shopping_cart_rounded,
            onPressed: onOrder,
          ),
        ],
      ]),
    );
  }
}

class PurchaseRow extends StatelessWidget {
  const PurchaseRow(this.order, {required this.onTap, super.key});
  final PurchaseOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final PurchaseOrder o = order;
    final (String status, RqStatusTone tone) = purchaseStatusText(l, o.status);
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    final bool late = o.isLate(DateTime.now());
    return RqCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Text(supplierName(l, o), style: AppTextStyles.bodyStrong),
        Text(
          <String>[
            o.number,
            o.lines.map((PurchaseLine i) => '${formatNumber(i.quantity)} × ${isolateText(i.name)}').take(3).join(' · '),
          ].join(' · '),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: small,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            RqStatusBadge(label: status, tone: tone),
            Text(formatMoney(o.total, currencyCode: o.currency), style: AppTextStyles.bodyStrong),
          ],
        ),
        if (o.expectedOn != null && o.status.canReceive) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(
            late ? l.poLate(formatDate(o.expectedOn!)) : l.poExpected(formatDate(o.expectedOn!)),
            style: late ? small?.copyWith(color: AppColors.warning.ink(context)) : small,
          ),
        ],
      ]),
    );
  }
}
