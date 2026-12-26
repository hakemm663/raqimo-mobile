import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/business/business_context.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/product.dart';
import '../cubit/products_cubit.dart';
import '../cubit/products_state.dart';
import '../widgets/product_form_sheet.dart';
import '../widgets/product_list_row.dart';
import 'product_detail_page.dart';

export '../widgets/product_picker_sheet.dart';
export 'product_detail_page.dart';

// ─────────────────────────── entry point ─────────────────────────────────────

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  /// For embedding inside a tab view without a Scaffold.
  static Widget tabBody() => BlocProvider<ProductsCubit>(
        create: (_) => getIt<ProductsCubit>()..load(),
        child: const _ProductsBody(),
      );

  @visibleForTesting
  static Widget buildForTest({
    required ProductsCubit cubit,
    String currencyCode = 'EGP',
  }) =>
      BlocProvider<ProductsCubit>.value(
        value: cubit,
        child: _ProductsBody(currencyCode: currencyCode),
      );

  @override
  Widget build(BuildContext context) => BlocProvider<ProductsCubit>(
        create: (_) => getIt<ProductsCubit>()..load(),
        child: const _StandalonePage(child: _ProductsBody()),
      );

  /// The page as a route opens it, frame included.
  @visibleForTesting
  static Widget routeForTest({required ProductsCubit cubit, String currencyCode = 'EGP'}) =>
      BlocProvider<ProductsCubit>.value(
        value: cubit,
        child: _StandalonePage(child: _ProductsBody(currencyCode: currencyCode)),
      );
}

/// Outside the Sales tab the list needs its own frame, back button and Add.
class _StandalonePage extends StatelessWidget {
  const _StandalonePage({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(
        title: l.navProducts,
        actions: <Widget>[
          RqIconChip(
            tooltip: l.addProduct,
            child: const Icon(Icons.add_rounded),
            onTap: () => _ProductsBody._showProductForm(context),
          ),
        ],
      ),
      body: child,
    );
  }
}

// ─────────────────────────── body ────────────────────────────────────────────

class _ProductsBody extends StatelessWidget {
  const _ProductsBody({this.currencyCode});
  final String? currencyCode;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocConsumer<ProductsCubit, ProductsState>(
      listener: (BuildContext context, ProductsState state) {
        if (state is ProductsLoaded) {
          if (state.submission is FormFailure) {
            AppSnackbar.error(
                context, (state.submission as FormFailure).message);
          } else if (state.submission is FormSuccess) {
            AppSnackbar.success(context, l.saveProduct);
          }
        }
        if (state is ProductsError) {
          AppSnackbar.error(context, state.message);
        }
      },
      builder: (BuildContext context, ProductsState state) => switch (state) {
        ProductsInitial() || ProductsLoading() => const _ProductsSkeleton(),
        ProductsOffline() => RqErrorState.offline(
            title: l.offlineStateTitle,
            message: l.offlineStateBody,
            retryLabel: l.retry,
            onRetry: () => context.read<ProductsCubit>().load(),
          ),
        ProductsEmpty() => RqEmptyState(
            icon: Icons.inventory_2_outlined,
            title: l.noProductsYetTitle,
            actionLabel: l.addFirstProductAction,
            onAction: () => _showProductForm(context),
          ),
        ProductsError(:final String message) => RqErrorState(
            title: l.loadProductsError,
            message: message,
            retryLabel: l.retry,
            onRetry: () => context.read<ProductsCubit>().load(),
          ),
        ProductsLoaded() => _ProductsLoaded(
            state: state,
            currencyCode: currencyCode ??
                getIt<BusinessContextCubit>().currencyCode,
          ),
      },
    );
  }

  static void _showProductForm(BuildContext context, {Product? existing}) {
    RqSheet.show<void>(
      context: context,
      builder: (_) => BlocProvider<ProductsCubit>.value(
        value: context.read<ProductsCubit>(),
        child: ProductFormSheet(
          existing: existing,
          currencyCode: resolveProductCurrency(context),
        ),
      ),
    );
  }
}

// ─────────────────────────── skeleton ────────────────────────────────────────

class _ProductsSkeleton extends StatelessWidget {
  const _ProductsSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: <Widget>[
        RqSkeleton(height: 44, radius: 12),
        const SizedBox(height: 10),
        Row(children: <Widget>[
          for (int i = 0; i < 3; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: RqSkeleton(height: 32, radius: 20)),
          ],
        ]),
        const SizedBox(height: 16),
        for (int i = 0; i < 6; i++) ...<Widget>[
          const SizedBox(height: 10),
          RqSkeleton(height: 60, radius: 12),
        ],
      ],
    );
  }
}

// ─────────────────────────── loaded state ────────────────────────────────────

enum _ProductFilter { all, lowOrOut, noCost }

class _ProductsLoaded extends StatefulWidget {
  const _ProductsLoaded({
    required this.state,
    this.currencyCode = 'EGP',
  });
  final ProductsLoaded state;
  final String currencyCode;

  @override
  State<_ProductsLoaded> createState() => _ProductsLoadedState();
}

class _ProductsLoadedState extends State<_ProductsLoaded> {
  _ProductFilter _filter = _ProductFilter.all;
  String _search = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Product> get _filtered {
    final ProductsLoaded s = widget.state;
    final String q = _search.toLowerCase();
    return s.products.where((Product p) {
      // Skip variant children — they appear under their parent row.
      if (p.parentId != null) return false;
      // Filter chip.
      final bool chipMatch = switch (_filter) {
        _ProductFilter.all => true,
        _ProductFilter.lowOrOut => p.isLowStock || p.isOutOfStock,
        _ProductFilter.noCost => p.costPrice == null,
      };
      if (!chipMatch) return false;
      // Search: also match if any variant name matches.
      if (q.isEmpty) return true;
      if (p.name.toLowerCase().contains(q)) return true;
      if (p.nameAr?.toLowerCase().contains(q) ?? false) return true;
      return s.products.any((Product v) =>
          v.parentId == p.id && v.name.toLowerCase().contains(q));
    }).toList();
  }

  /// Variants belonging to [parentId].
  List<Product> _variantsOf(String parentId) => widget.state.products
      .where((Product p) => p.parentId == parentId)
      .toList();

  int get _lowOrOutCount => widget.state.products
      .where((Product p) =>
          p.parentId == null && (p.isLowStock || p.isOutOfStock))
      .length;

  int get _noCostCount => widget.state.products
      .where((Product p) => p.parentId == null && p.costPrice == null)
      .length;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String cur = widget.currencyCode;
    final List<Product> visible = _filtered;

    return RqRefresh(
      onRefresh: () => context.read<ProductsCubit>().load(),
      child: CustomScrollView(
        slivers: <Widget>[
          // ── Search ───────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: RqSearchField(
                controller: _searchCtrl,
                hint: l.searchProducts,
                onChanged: (String v) => setState(() => _search = v),
                onClear: () => setState(() {
                  _searchCtrl.clear();
                  _search = '';
                }),
              ),
            ),
          ),

          // ── Filter chips ─────────────────────────────────────────────
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: <Widget>[
                  _Chip(
                    label: '${l.productsFilterAll} · ${widget.state.totalCount}',
                    selected: _filter == _ProductFilter.all,
                    onTap: () => setState(() => _filter = _ProductFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _Chip(
                    label: _lowOrOutCount > 0
                        ? '${l.productsFilterLowStock} · $_lowOrOutCount'
                        : l.productsFilterLowStock,
                    selected: _filter == _ProductFilter.lowOrOut,
                    onTap: () =>
                        setState(() => _filter = _ProductFilter.lowOrOut),
                    accent: AppColors.warning,
                  ),
                  const SizedBox(width: 8),
                  _Chip(
                    label: _noCostCount > 0
                        ? '${l.productsFilterNoCost} · $_noCostCount'
                        : l.productsFilterNoCost,
                    selected: _filter == _ProductFilter.noCost,
                    onTap: () =>
                        setState(() => _filter = _ProductFilter.noCost),
                  ),
                ],
              ),
            ),
          ),

          // ── Product list ─────────────────────────────────────────────
          if (visible.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 60),
                child: RqEmptyState(
                  icon: Icons.search_off_rounded,
                  title: _search.isNotEmpty
                      ? l.noResultsForQuery(_search)
                      : l.noProductsYet,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.separated(
                itemCount: visible.length,
                separatorBuilder: (_, __) =>
                    const RqRowDivider(startInset: 56),
                itemBuilder: (BuildContext context, int i) {
                  final Product p = visible[i];
                  final int variantCount = _variantsOf(p.id).length;
                  return ProductListRow(
                    product: p,
                    currencyCode: cur,
                    isFirst: i == 0,
                    isLast: i == visible.length - 1,
                    variantCount: variantCount,
                    onTap: () => _openDetail(context, p),
                    onEdit: () =>
                        _ProductsBody._showProductForm(context, existing: p),
                  );
                },
              ),
            ),

          SliverPadding(
              padding:
                  EdgeInsets.only(bottom: pageBottomPadding(context) + 8)),
        ],
      ),
    );
  }

  void _openDetail(BuildContext context, Product p) {
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<ProductsCubit>.value(
          value: context.read<ProductsCubit>(),
          child: ProductDetailPage(productId: p.id, product: p),
        ),
      ),
    );
  }
}

// ─────────────────────────── filter chip ─────────────────────────────────────

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.accent,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return RqChip(
      label: label,
      selected: selected,
      onTap: onTap,
    );
  }
}

