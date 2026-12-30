import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/web_link.dart';
import '../../../../core/widgets/own_way_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../orders/presentation/widgets/order_labels.dart';
import '../../../products/presentation/widgets/product_glyph.dart';
import '../../domain/entities/chat_card.dart';
import 'chat_cards.dart';

/// Products side by side, as the customer swipes them.
class ProductsView extends StatelessWidget {
  const ProductsView(this.card, {super.key});
  final ProductsCard card;

  static const double _width = 148;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        if (card.text case final String text)
          Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: OwnWayText(text)),
        Semantics(
          label: AppLocalizations.of(context)!.chatKindProduct,
          container: true,
          explicitChildNodes: true,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                for (final (int i, CardLine p) in card.items.indexed) ...<Widget>[
                  if (i > 0) const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    width: _width,
                    child: RqCard(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                        ProductGlyphTile(
                            name: p.name,
                            imageUrl: p.image,
                            size: _width - 2 * AppSpacing.sm - 2,
                            borderRadius: BorderRadius.circular(12)),
                        const SizedBox(height: AppSpacing.sm),
                        Text(isolateText(p.name),
                            style: AppTextStyles.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                        if (p.price case final double price)
                          Text(formatMoney(price, currencyCode: card.currency),
                              style: Theme.of(context).textTheme.bodySmall),
                      ]),
                    ),
                  ),
                ],
              ]),
            ),
          ),
        ),
      ]);
}

/// The customer's cart, to become an order.
class CartView extends StatelessWidget {
  const CartView(this.card, {this.onMakeOrder, super.key});
  final CartCard card;

  /// Null for someone who may not make orders.
  final VoidCallback? onMakeOrder;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return ChatCardBox(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(children: <Widget>[
          const RqIconTile(icon: Icons.shopping_cart_outlined, color: AppColors.brandBlue),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(l.shopCart, style: AppTextStyles.bodyStrong)),
        ]),
        const SizedBox(height: AppSpacing.md),
        _Lines(card.lines, card.currency),
        if (card.total case final double total) _Total(total, card.currency),
        if (card.note case final String note)
          Padding(padding: const EdgeInsets.only(top: AppSpacing.sm), child: OwnWayText(note)),
        if (card.lines.any((CardLine x) => x.priceChanged))
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child:
                Text(l.shopPriceChanged, style: AppTextStyles.caption.copyWith(color: AppColors.warning.ink(context))),
          ),
        if (onMakeOrder != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          RqButton.secondary(label: l.shopMakeOrder, size: RqButtonSize.small, onPressed: onMakeOrder),
        ],
      ]),
    );
  }
}

/// An order as the customer got it.
class OrderView extends StatelessWidget {
  const OrderView(this.card, {super.key});
  final OrderCard card;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return ChatCardBox(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            Text(isolateText(card.number), style: AppTextStyles.bodyStrong),
            RqStatusBadge(label: orderStatusLabel(l, card.status), tone: orderStatusTone(card.status)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _Lines(card.lines, card.currency),
        _Total(card.total, card.currency),
        if (card.link case final String link) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          RqButton.secondary(
              label: l.shopInvoice, size: RqButtonSize.small, onPressed: () => openWebLink(link, inApp: true)),
        ],
      ]),
    );
  }
}

class _Lines extends StatelessWidget {
  const _Lines(this.lines, this.currency);
  final List<CardLine> lines;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    return Column(children: <Widget>[
      for (final CardLine x in lines)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Row(children: <Widget>[
            ProductGlyphTile(name: x.name, imageUrl: x.image, size: 36),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                Text('${formatNumber(x.quantity)} × ${isolateText(x.name)}',
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                if (x.total case final double total) Text(formatMoney(total, currencyCode: currency), style: small),
                if (x.priceChanged)
                  Text(l.shopPriceNow(formatMoney(x.priceNow!, currencyCode: currency)),
                      style: AppTextStyles.caption.copyWith(color: AppColors.warning.ink(context))),
              ]),
            ),
          ]),
        ),
    ]);
  }
}

class _Total extends StatelessWidget {
  const _Total(this.total, this.currency);
  final double total;
  final String currency;

  @override
  Widget build(BuildContext context) => Column(children: <Widget>[
        const Divider(height: AppSpacing.lg),
        Row(children: <Widget>[
          Text(AppLocalizations.of(context)!.total),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(formatMoney(total, currencyCode: currency),
                style: AppTextStyles.bodyStrong, textAlign: TextAlign.end),
          ),
        ]),
      ]);
}

/// Above the words of a customer who came from a product.
class AskedAbout extends StatelessWidget {
  const AskedAbout(this.product, {super.key});
  final AskedProduct product;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: ChatCardBox(
          child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
            ProductGlyphTile(name: product.name, imageUrl: product.image, size: 40),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                Text(AppLocalizations.of(context)!.shopAsked, style: AppTextStyles.caption),
                Text(isolateText(product.name),
                    style: AppTextStyles.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (product.price case final double price)
                  Text(formatMoney(price, currencyCode: product.currency),
                      style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
          ]),
        ),
      );
}
