import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/catalog.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/product_usecases.dart';
import 'product_glyph.dart';
import 'variant_chooser.dart';

/// Pick a saved product, for an order or an invoice line.
///
/// [forOrder]: the pick leaves stock, so what ran out cannot be chosen.
Future<Product?> pickProduct(BuildContext context, {bool forOrder = false}) => RqSheet.show<Product>(
      context: context,
      title: AppLocalizations.of(context)!.pickSavedProduct,
      contentPadding: const EdgeInsets.only(top: AppSpacing.md),
      builder: (_) => _Picker(
        load: getIt<GetCatalog>().call,
        currency: getIt<BusinessContextCubit>().currencyCode,
        forOrder: forOrder,
      ),
    );

class _Picker extends StatefulWidget {
  const _Picker({required this.load, required this.currency, required this.forOrder});
  final Future<Either<Failure, Catalog>> Function() load;
  final String currency;
  final bool forOrder;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  final TextEditingController _search = TextEditingController();
  Either<Failure, Catalog>? _catalog;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_catalog != null) setState(() => _catalog = null);
    final Either<Failure, Catalog> r = await widget.load();
    if (mounted) setState(() => _catalog = r);
  }

  Future<void> _pick(Catalog catalog, Product p) async {
    final List<Product> variants = catalog.variantsOf(p);
    final Product? chosen = variants.isEmpty
        ? p
        : await chooseVariant(context,
            style: p, variants: variants, currency: widget.currency, stockMatters: widget.forOrder);
    if (chosen != null && mounted) Navigator.of(context).pop(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Size screen = MediaQuery.sizeOf(context);
    // The sheet scrolls its content, so the list needs a height of its own.
    // It gives way to the keyboard.
    final double height = math.max(
        220, math.min(screen.height * 0.6, screen.height * 0.85 - MediaQuery.viewInsetsOf(context).bottom - 80));
    return SizedBox(
      height: height,
      child: Column(children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: RqSearchField(
            controller: _search,
            hint: l.searchProducts,
            onChanged: (_) => setState(() {}),
            onClear: () => setState(_search.clear),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: switch (_catalog) {
            null => const RqSkeletonPage(),
            final Either<Failure, Catalog> r => r.fold(
                (Failure f) => RqErrorState(
                    title: l.loadProductsError, message: failureText(l, f), retryLabel: l.retry, onRetry: _load),
                (Catalog c) => _list(l, c),
              ),
          },
        ),
      ]),
    );
  }

  Widget _list(AppLocalizations l, Catalog catalog) {
    final List<Product> found = catalog.search(_search.text);
    if (found.isEmpty) {
      return Center(
          child: Text(_search.text.trim().isEmpty ? l.noActiveProducts : l.noResultsForQuery(_search.text.trim())));
    }
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: found.length,
      itemBuilder: (_, int i) {
        final Product p = found[i];
        final int options = catalog.variantsOf(p).length;
        final bool out = widget.forOrder && options == 0 && p.isOutOfStock;
        return Opacity(
          opacity: out ? 0.5 : 1,
          child: RqListRow(
            leading: ProductGlyphTile(name: p.name, imageUrl: p.imageUrl, size: 40),
            title: isolateText(p.fullName),
            subtitle: options > 0
                ? l.posVariantCount(formatNumber(options))
                : <String>[
                    formatMoney(p.unitPrice, currencyCode: widget.currency),
                    if (out)
                      l.ordersOutOfStock
                    else if (widget.forOrder && p.trackStock == true && p.stockQty != null)
                      l.ordersLeft(formatNumber(p.stockQty!)),
                  ].join(' · '),
            showChevron: options > 0,
            onTap: out ? null : () => _pick(catalog, p),
          ),
        );
      },
    );
  }
}
