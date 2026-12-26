import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/product.dart';
import 'product_glyph.dart';

/// Asks which size or colour of [style] is meant. Null when dismissed.
Future<Product?> chooseVariant(
  BuildContext context, {
  required Product style,
  required List<Product> variants,
  required String currency,
  bool stockMatters = true,
}) =>
    RqSheet.show<Product>(
      context: context,
      title: '${isolateText(style.name)} · ${AppLocalizations.of(context)!.posChooseVariant}',
      contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      builder: (BuildContext ctx) {
        final AppLocalizations l = AppLocalizations.of(ctx)!;
        return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          for (final Product v in variants)
            Opacity(
              opacity: stockMatters && v.isOutOfStock ? 0.5 : 1,
              child: RqListRow(
                leading: ProductGlyphTile(name: v.name, imageUrl: v.imageUrl ?? style.imageUrl, size: 40),
                title: isolateText(v.variantLabel ?? v.name),
                subtitle: v.isOutOfStock
                    ? l.ordersOutOfStock
                    : v.trackStock == true && v.stockQty != null
                        ? l.ordersLeft(formatNumber(v.stockQty!))
                        : null,
                trailingText: formatMoney(v.unitPrice, currencyCode: currency),
                showChevron: false,
                onTap: stockMatters && v.isOutOfStock ? null : () => Navigator.of(ctx).pop(v),
              ),
            ),
        ]);
      },
    );
