import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/di/injection.dart';
import '../../../../core/business/business_context.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../stock/domain/entities/stock.dart';
import '../../../stock/presentation/cubit/stock_movements_cubit.dart';
import '../../../stock/presentation/widgets/record_stock_sheet.dart';
import '../../../stock/presentation/widgets/stock_movement_row.dart';
import '../../../invoices/domain/entities/invoice_line_item.dart';
import '../../../invoices/presentation/pages/create_invoice_page.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/product_usecases.dart';
import '../cubit/products_cubit.dart';
import '../widgets/product_form_sheet.dart';
import '../widgets/product_glyph.dart';
import '../widgets/product_stock_bar.dart';

// ─────────────────────────── page ────────────────────────────────────────────

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({
    required this.productId,
    required this.product,
    super.key,
  });

  final String productId;
  final Product product;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StockMovementsCubit>(
      create: (_) =>
          getIt<StockMovementsCubit>()..load(productId),
      child: _ProductDetailView(product: product),
    );
  }
}

// ─────────────────────────── view ────────────────────────────────────────────

class _ProductDetailView extends StatefulWidget {
  const _ProductDetailView({required this.product});
  final Product product;

  @override
  State<_ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<_ProductDetailView> {
  /// Read again after its stock changes.
  late Product product = widget.product;

  bool get _isService =>
      product.unit == 'service' ||
      product.unit == 'hour' ||
      product.unit == 'day';

  bool get _hasStock =>
      !_isService && product.trackStock == true && product.stockQty != null;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String cur = getIt<BusinessContextCubit>().currencyCode;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final double? margin = product.costPrice != null && product.costPrice! > 0
        ? ((product.unitPrice - product.costPrice!) / product.unitPrice) * 100
        : null;

    return Scaffold(
      appBar: RqAppBar(
        title: l.productsDetailTitle,
        actions: <Widget>[
          RqIconChip(
            child: const Icon(Icons.edit_outlined),
            tooltip: l.editProduct,
            onTap: () => _openEdit(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          // ── Hero: glyph / photo + name ────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ProductGlyphTile(name: product.name, imageUrl: product.imageUrl, size: 72,
                  borderRadius: BorderRadius.circular(20)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(product.name,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    if (product.nameAr != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(product.nameAr!,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary)),
                    ],
                    if (!product.isActive) ...<Widget>[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.darkTextTertiary
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(l.productsInactive,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary)),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ── Price / cost / margin row ─────────────────────────────
          _StatRow(children: <Widget>[
            _Stat(
              label: l.unitPrice,
              value: formatMoney(product.unitPrice, currencyCode: cur),
              accent: AppColors.brandBlue,
            ),
            if (product.costPrice != null)
              _Stat(
                label: l.productsCostLabel,
                value: formatMoney(product.costPrice!, currencyCode: cur),
                accent: AppColors.warning,
              ),
            if (margin != null)
              _Stat(
                label: l.marginLabel('${margin.round()}'),
                value: '${margin.round()}%',
                accent: AppColors.positive,
              ),
          ]),
          const SizedBox(height: 16),

          // ── Stock ─────────────────────────────────────────────────
          if (_hasStock) ...<Widget>[
            _SectionTitle(l.productsTrackStock),
            const SizedBox(height: 8),
            RqCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  RqListRow(
                    title: l.productsQtyLeft(
                        formatNumber(product.stockQty!)),
                    showChevron: false,
                    trailing: product.isOutOfStock
                        ? _StatusPill(label: l.productsOutOfStockBadge,
                            color: AppColors.warning)
                        : product.isLowStock
                            ? _StatusPill(label: l.productsLowStockBadge,
                                color: AppColors.warning)
                            : null,
                  ),
                  const RqRowDivider(),
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(16, 4, 16, 14),
                    child: ProductStockBar(
                      qty: product.stockQty!,
                      threshold: product.lowStockThreshold ?? 5,
                      isOut: product.isOutOfStock,
                      height: 6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // ── Revenue ───────────────────────────────────────────────
          if (product.totalRevenue > 0 || product.timesSold > 0) ...<Widget>[
            _StatRow(children: <Widget>[
              _Stat(
                label: l.productsRevenueLabel,
                value: formatMoney(product.totalRevenue, currencyCode: cur),
                accent: AppColors.positive,
              ),
              _Stat(
                label: l.productsItemsSoldLabel(product.timesSold),
                value: formatNumber(product.timesSold.toDouble()),
                accent: AppColors.brandBlue,
              ),
              if (product.totalQty > 0)
                _Stat(
                  label: l.productsUnitsSoldLabel(
                      formatNumber(product.totalQty)),
                  value: formatNumber(product.totalQty),
                  accent: AppColors.brandTeal,
                ),
            ]),
            const SizedBox(height: 16),
          ],

          // ── Stock movements ───────────────────────────────────────
          if (!_isService) ...<Widget>[
            _SectionTitle(l.productsStockMovements),
            const SizedBox(height: 8),
            BlocBuilder<StockMovementsCubit, StockMovementsState>(
              builder: (BuildContext context, StockMovementsState s) => switch (s.movements) {
                null => const RqSkeleton(height: 80),
                final Either<Failure, List<StockMovement>> r => r.fold(
                    (Failure f) => RqInlineError(failureText(l, f)),
                    (List<StockMovement> all) => all.isEmpty
                        ? Text(l.stockEmpty, style: Theme.of(context).textTheme.bodyMedium)
                        : RqCard(
                            padding: EdgeInsets.zero,
                            child: Column(children: <Widget>[
                              for (final (int i, StockMovement m) in all.take(10).indexed) ...<Widget>[
                                if (i > 0) const RqRowDivider(startInset: 68),
                                StockMovementRow(m, showProduct: false),
                              ],
                            ]),
                          ),
                  ),
              },
            ),
            const SizedBox(height: 16),
          ],

          // ── Actions ───────────────────────────────────────────────
          if (_hasStock || product.trackBatches)
            BlocSelector<StockMovementsCubit, StockMovementsState, bool>(
              selector: (StockMovementsState s) => s.canWrite,
              builder: (BuildContext context, bool canWrite) =>
                  canWrite ? RqButton.primary(label: l.stockRecord, onPressed: _recordStock) : const SizedBox.shrink(),
            ),
          const SizedBox(height: 8),
          RqButton.secondary(
            label: l.productsAddToInvoice,
            onPressed: () => _openCreateInvoice(context),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _openEdit(BuildContext context) {
    final ProductsCubit? cubit = context.read<ProductsCubit?>();
    if (cubit == null) return;
    RqSheet.show<void>(
      context: context,
      builder: (_) => BlocProvider<ProductsCubit>.value(
        value: cubit,
        child: ProductFormSheet(
          existing: product,
          currencyCode: resolveProductCurrency(context),
        ),
      ),
    );
  }

  Future<void> _recordStock() async {
    final StockMovementsCubit history = context.read<StockMovementsCubit>();
    final ProductsCubit? list = context.read<ProductsCubit?>();
    if (!await showRecordStock(context, product: product)) return;
    final Either<Failure, Product> fresh = await getIt<GetProduct>()(product.id);
    if (!mounted) return;
    if (fresh.toNullable() case final Product p) setState(() => product = p);
    await Future.wait(<Future<void>>[history.load(product.id), if (list != null) list.load()]);
  }

  void _openCreateInvoice(BuildContext context) {
    final item = InvoiceLineItem(
      description: product.name,
      quantity: 1,
      unitPrice: product.unitPrice,
      productId: product.id,
    );
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CreateInvoicePage(initialItem: item),
      ),
    );
  }
}

// ─────────────────────────── small components ────────────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title,
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(fontWeight: FontWeight.w700));
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < children.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: children[i]),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(
      {required this.label, required this.value, required this.accent});
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(Icons.bar_chart_rounded, size: 12, color: accent),
          ),
          const SizedBox(height: 6),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.55)),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(label,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: color, fontWeight: FontWeight.w700)),
    );
  }
}
