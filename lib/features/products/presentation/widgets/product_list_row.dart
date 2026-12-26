import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/product.dart';
import 'product_glyph.dart';
import 'product_stock_bar.dart';

/// One row in the products list. Shows glyph/photo, name, price, stock bar.
/// Services show price/unit, never stock.
class ProductListRow extends StatelessWidget {
  const ProductListRow({
    required this.product,
    required this.currencyCode,
    required this.onTap,
    required this.onEdit,
    this.isFirst = false,
    this.isLast = false,
    this.variantCount = 0,
    super.key,
  });

  final Product product;
  final String currencyCode;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final bool isFirst;
  final bool isLast;
  /// Number of variant children. When > 0, shows an "N options" badge.
  final int variantCount;

  bool get _isService =>
      product.unit == 'service' ||
      product.unit == 'hour' ||
      product.unit == 'day';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isLow = product.isLowStock;
    final bool isOut = product.isOutOfStock;

    final BorderRadius br = BorderRadius.vertical(
      top: isFirst ? const Radius.circular(14) : Radius.zero,
      bottom: isLast ? const Radius.circular(14) : Radius.zero,
    );

    final Color surface =
        isDark ? AppColors.darkSurface : AppColors.lightSurface;

    return Material(
      color: surface,
      borderRadius: br,
      child: InkWell(
        onTap: onTap,
        borderRadius: br,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: <Widget>[
              ProductGlyphTile(
                name: product.name,
                imageUrl: product.imageUrl,
                size: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(children: <Widget>[
                      Expanded(
                        child: Text(
                          product.name,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (variantCount > 0) ...<Widget>[
                        const SizedBox(width: 6),
                        ProductSmallBadge(
                          label: '$variantCount ${l.productsVariantOptions}',
                          color: AppColors.info,
                        ),
                      ],
                      if (!product.isActive) ...<Widget>[
                        const SizedBox(width: 6),
                        ProductSmallBadge(
                            label: l.productsInactive,
                            color: isDark
                                ? AppColors.darkTextTertiary
                                : AppColors.lightTextSecondary),
                      ],
                    ]),
                    const SizedBox(height: 2),
                    if (_isService)
                      Text(
                        '${formatMoney(product.unitPrice, currencyCode: currencyCode)}'
                        '${product.unit != null ? " / ${product.unit}" : ""}',
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 1,
                      )
                    else ...<Widget>[
                      Text(
                        formatMoney(product.unitPrice,
                            currencyCode: currencyCode),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (product.trackStock == true &&
                          product.stockQty != null) ...<Widget>[
                        const SizedBox(height: 4),
                        Row(children: <Widget>[
                          Expanded(
                            child: ProductStockBar(
                              qty: product.stockQty!,
                              threshold: product.lowStockThreshold ?? 5,
                              isOut: isOut,
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (isOut)
                            // Out of stock is amber, never red (red = delete/error).
                            ProductSmallBadge(
                                label: l.productsOutOfStockBadge,
                                color: AppColors.warning)
                          else if (isLow)
                            ProductSmallBadge(
                                label: l.productsLowStockBadge,
                                color: AppColors.warning)
                          else
                            Text(
                              l.productsQtyLeft(
                                  formatNumber(product.stockQty!)),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary,
                                  ),
                            ),
                        ]),
                      ],
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.lightTextSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tiny tinted label — used for "Low stock", "Out of stock", "Inactive".
class ProductSmallBadge extends StatelessWidget {
  const ProductSmallBadge(
      {required this.label, required this.color, super.key});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(label,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: color, fontWeight: FontWeight.w600)),
    );
  }
}
