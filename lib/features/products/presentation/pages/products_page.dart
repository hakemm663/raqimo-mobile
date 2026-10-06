import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/gradient_fab.dart';
import '../../../../core/widgets/raqimo_bottom_nav_bar.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../../core/widgets/raqimo_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/product_usecases.dart';
import '../cubit/products_cubit.dart';
import '../cubit/products_state.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductsCubit>(
      create: (_) => getIt<ProductsCubit>()..load(),
      child: const _ProductsView(),
    );
  }
}

class _ProductsView extends StatelessWidget {
  const _ProductsView();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RaqimoAppBar(title: l.productsTitle),
      floatingActionButton: Padding(
        padding: RaqimoBottomNavBar.fabPadding(context),
        child: GradientFab(
          heroTag: 'fab_add_product',
          icon: Icons.add,
          tooltip: l.addProduct,
          onPressed: () => _showProductForm(context),
        ),
      ),
      body: BlocConsumer<ProductsCubit, ProductsState>(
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
        builder: (BuildContext context, ProductsState state) {
          return switch (state) {
            ProductsInitial() || ProductsLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            ProductsError(:final message) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    RaqimoButton.tonal(
                      onPressed: () => context.read<ProductsCubit>().load(),
                      label: l.retry,
                    ),
                  ],
                ),
              ),
            ProductsLoaded(
              :final products,
              :final insights,
              :final submission
            ) =>
              _LoadedBody(
                  state: ProductsLoaded(
                      products: products,
                      insights: insights,
                      submission: submission)),
          };
        },
      ),
    );
  }

  static void _showProductForm(BuildContext context, {Product? existing}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider<ProductsCubit>.value(
        value: context.read<ProductsCubit>(),
        child: _ProductFormSheet(existing: existing),
      ),
    );
  }
}

class _LoadedBody extends StatelessWidget {
  const _LoadedBody({required this.state});
  final ProductsLoaded state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String cur =
        context.read<ProductsCubit>().state is ProductsLoaded ? 'EGP' : 'EGP';
    final ProductInsights ins = state.insights;

    return RefreshIndicator(
      onRefresh: () => context.read<ProductsCubit>().load(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: <Widget>[
          Text(l.productsSubtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  )),
          const SizedBox(height: 16),

          // ── Summary KPI row ──────────────────────────────────────────
          Row(children: <Widget>[
            Expanded(
                child: _KpiTile(
                    label: l.productsTracked,
                    value: '${ins.totalProducts}',
                    icon: Icons.inventory_2_outlined,
                    accent: AppColors.brand)),
            const SizedBox(width: 10),
            Expanded(
                child: _KpiTile(
                    label: l.unitsSold,
                    value: ins.totalSold.toStringAsFixed(
                        ins.totalSold == ins.totalSold.truncate() ? 0 : 1),
                    icon: Icons.bar_chart_rounded,
                    accent: AppColors.positive)),
            const SizedBox(width: 10),
            Expanded(
                child: _KpiTile(
                    label: l.totalRevenueStat,
                    value: formatMoney(ins.totalRevenue, currencyCode: cur),
                    icon: Icons.trending_up_rounded,
                    accent: AppColors.brandBlue,
                    compact: true)),
          ]),
          const SizedBox(height: 16),

          // ── Missing cost banner ──────────────────────────────────────
          if (ins.missingCost.isNotEmpty) ...<Widget>[
            _CostBanner(count: ins.missingCost.length),
            const SizedBox(height: 12),
          ],

          // ── Best sellers ─────────────────────────────────────────────
          if (ins.bestSellers.isNotEmpty) ...<Widget>[
            _InsightSection(
              title: l.topByRevenue,
              icon: Icons.emoji_events_outlined,
              accent: AppColors.warning,
              items: ins.bestSellers,
              currencyCode: cur,
            ),
            const SizedBox(height: 12),
          ],

          // ── Highest margin ───────────────────────────────────────────
          if (ins.marginLeaders.isNotEmpty) ...<Widget>[
            _InsightSection(
              title: l.highestMargin,
              icon: Icons.insights_rounded,
              accent: AppColors.positive,
              items: ins.marginLeaders,
              currencyCode: cur,
              showMargin: true,
            ),
            const SizedBox(height: 12),
          ],

          // ── Not selling lately ───────────────────────────────────────
          if (ins.slowMovers.isNotEmpty) ...<Widget>[
            _InsightSection(
              title: l.notSellingLately,
              icon: Icons.hourglass_bottom_rounded,
              accent: AppColors.negative,
              items: ins.slowMovers,
              currencyCode: cur,
            ),
            const SizedBox(height: 12),
          ],

          const Divider(),
          const SizedBox(height: 8),

          // ── Full product list ────────────────────────────────────────
          if (state.products.isEmpty)
            _EmptyState()
          else
            for (final Product p in state.products)
              _ProductTile(
                product: p,
                currencyCode: cur,
                onTap: () =>
                    _ProductsView._showProductForm(context, existing: p),
                onDelete: () => _confirmDelete(context, p),
              ),
        ],
      ),
    );
  }

  static Future<void> _confirmDelete(
      BuildContext context, Product product) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l.deleteProductTitle),
        content: Text(l.deleteProductBody),
        actions: <Widget>[
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l.cancel)),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: TextButton.styleFrom(
                  foregroundColor: Theme.of(ctx).colorScheme.error),
              child: Text(l.delete)),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      // Fire-and-forget: the cubit re-emits loaded state with the result.
      // ignore: unawaited_futures
      context.read<ProductsCubit>().deleteProduct(product.id);
    }
  }
}

// ── KPI tile ──────────────────────────────────────────────────────────────

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    this.compact = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 14, color: accent),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 2),
            Text(label,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

// ── Missing cost banner ───────────────────────────────────────────────────

class _CostBanner extends StatelessWidget {
  const _CostBanner({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: isDark ? 0.18 : 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.30)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.info_outline_rounded,
              color: AppColors.warning, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l.addCostPrompt,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600)),
                Text(l.addCostBody(count),
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Insight section ───────────────────────────────────────────────────────

class _InsightSection extends StatelessWidget {
  const _InsightSection({
    required this.title,
    required this.icon,
    required this.accent,
    required this.items,
    required this.currencyCode,
    this.showMargin = false,
  });

  final String title;
  final IconData icon;
  final Color accent;
  final List<ProductInsightItem> items;
  final String currencyCode;
  final bool showMargin;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(children: <Widget>[
              Icon(icon, color: accent, size: 16),
              const SizedBox(width: 6),
              Text(title,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 10),
            for (int i = 0; i < items.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(height: 8),
              _InsightRow(
                  item: items[i],
                  rank: i + 1,
                  currencyCode: currencyCode,
                  showMargin: showMargin),
            ],
          ],
        ),
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({
    required this.item,
    required this.rank,
    required this.currencyCode,
    required this.showMargin,
  });

  final ProductInsightItem item;
  final int rank;
  final String currencyCode;
  final bool showMargin;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Product p = item.product;
    final String trailing = showMargin && item.marginPct != null
        ? l.marginLabel(item.marginPct!.toStringAsFixed(0))
        : formatMoney(p.totalRevenue, currencyCode: currencyCode);

    return Row(children: <Widget>[
      CircleAvatar(
        radius: 12,
        backgroundColor: AppColors.brand.withValues(alpha: 0.14),
        child: Text('$rank',
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.brand)),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(p.name,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium),
      ),
      Text(trailing,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(fontWeight: FontWeight.w700)),
    ]);
  }
}

// ── Empty state ───────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: <Widget>[
          Icon(Icons.inventory_2_outlined,
              size: 48,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.30)),
          const SizedBox(height: 12),
          Text(l.noProductsYet, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(l.addFirstProduct,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ── Product tile ──────────────────────────────────────────────────────────

class _ProductTile extends StatelessWidget {
  const _ProductTile({
    required this.product,
    required this.currencyCode,
    required this.onTap,
    required this.onDelete,
  });

  final Product product;
  final String currencyCode;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String soldLabel =
        product.timesSold == 0 ? l.neverSold : l.soldCount(product.timesSold);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.brand.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.inventory_2_outlined,
            size: 20, color: AppColors.brand),
      ),
      title: Text(product.name,
          style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        '${formatMoney(product.unitPrice, currencyCode: currencyCode)} · $soldLabel',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!product.isActive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('Off', style: Theme.of(context).textTheme.bodySmall),
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            onPressed: onDelete,
            color: Theme.of(context).colorScheme.error,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}

// ── Product form sheet ────────────────────────────────────────────────────

class _ProductFormSheet extends StatefulWidget {
  const _ProductFormSheet({this.existing});
  final Product? existing;

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _nameArCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _costCtrl;
  String? _unit;
  bool _isActive = true;
  bool _submitted = false;

  static const List<String> _units = <String>[
    'unit',
    'hour',
    'day',
    'kg',
    'litre',
    'piece',
    'service',
  ];

  @override
  void initState() {
    super.initState();
    final Product? p = widget.existing;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _nameArCtrl = TextEditingController(text: p?.nameAr ?? '');
    _priceCtrl = TextEditingController(
        text: p != null ? p.unitPrice.toStringAsFixed(2) : '');
    _costCtrl = TextEditingController(
        text: p?.costPrice != null ? p!.costPrice!.toStringAsFixed(2) : '');
    _unit = p?.unit;
    _isActive = p?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nameArCtrl.dispose();
    _priceCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;

    final double? price = double.tryParse(_priceCtrl.text);
    final double? cost =
        _costCtrl.text.trim().isEmpty ? null : double.tryParse(_costCtrl.text);
    if (price == null) return;

    final Product product = Product(
      id: widget.existing?.id ?? '',
      name: _nameCtrl.text.trim(),
      nameAr: _nameArCtrl.text.trim().isEmpty ? null : _nameArCtrl.text.trim(),
      unit: _unit,
      unitPrice: price,
      costPrice: cost,
      isActive: _isActive,
      timesSold: widget.existing?.timesSold ?? 0,
      totalQty: widget.existing?.totalQty ?? 0,
      totalRevenue: widget.existing?.totalRevenue ?? 0,
    );

    final ProductsCubit cubit = context.read<ProductsCubit>();
    if (widget.existing != null) {
      cubit.updateProduct(widget.existing!.id, product);
    } else {
      cubit.createProduct(product);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final double bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Form(
              key: _formKey,
              autovalidateMode: _submitted
                  ? AutovalidateMode.always
                  : AutovalidateMode.disabled,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant
                              .withAlpha(76),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    widget.existing != null ? l.editProduct : l.addProduct,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l.productName,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (String? v) =>
                        (v == null || v.trim().isEmpty) ? l.required : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nameArCtrl,
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(
                      labelText: l.productNameAr,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(children: <Widget>[
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: _priceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: l.unitPrice,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (String? v) =>
                            (double.tryParse(v ?? '') ?? -1) < 0
                                ? l.enterPrice
                                : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: _unit,
                        decoration: InputDecoration(
                          labelText: l.unitLabel,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        items: <DropdownMenuItem<String>>[
                          const DropdownMenuItem<String>(
                              value: null, child: Text('—')),
                          for (final String u in _units)
                            DropdownMenuItem<String>(value: u, child: Text(u)),
                        ],
                        onChanged: (String? v) => setState(() => _unit = v),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _costCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: l.costPriceOptional,
                      helperText: l.costPriceHint,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Active'),
                    value: _isActive,
                    onChanged: (bool v) => setState(() => _isActive = v),
                  ),
                  const SizedBox(height: 20),
                  Row(children: <Widget>[
                    Expanded(
                      child: RaqimoButton.outline(
                        onPressed: () => Navigator.of(context).pop(),
                        label: l.cancel,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RaqimoButton.filled(
                        onPressed: _submit,
                        label: l.saveProduct,
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Product picker (used from invoice line-item sheet) ────────────────────

/// A lightweight search-and-pick sheet for selecting a saved product from the
/// new-invoice line-item flow. Resolves [GetProducts] directly from [getIt]
/// since it is a pure UI picker with no business logic — just loading and
/// choosing.
class ProductPickerSheet extends StatefulWidget {
  const ProductPickerSheet({super.key});

  @override
  State<ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<ProductPickerSheet> {
  List<Product>? _products;
  String _query = '';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result =
        await getIt<GetProducts>()(const GetProductsParams(activeOnly: true));
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _error = 'Could not load products.';
        _loading = false;
      }),
      (products) => setState(() {
        _products = products;
        _loading = false;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final double bottom = MediaQuery.viewInsetsOf(context).bottom;
    final List<Product> filtered = (_products ?? <Product>[])
        .where((Product p) =>
            _query.isEmpty ||
            p.name.toLowerCase().contains(_query.toLowerCase()))
        .toList(growable: false);

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (BuildContext context, ScrollController scrollCtrl) {
          return Material(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Column(children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant
                          .withAlpha(76),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Text(l.pickSavedProduct,
                    style: Theme.of(context).textTheme.titleLarge),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: l.searchProducts,
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    isDense: true,
                  ),
                  onChanged: (String v) => setState(() => _query = v),
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                        ? Center(child: Text(_error!))
                        : filtered.isEmpty
                            ? Center(child: Text(l.noActiveProducts))
                            : ListView.builder(
                                controller: scrollCtrl,
                                itemCount: filtered.length,
                                itemBuilder: (BuildContext context, int i) {
                                  final Product p = filtered[i];
                                  return ListTile(
                                    leading: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: AppColors.brand
                                            .withValues(alpha: 0.10),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                          Icons.inventory_2_outlined,
                                          size: 18,
                                          color: AppColors.brand),
                                    ),
                                    title: Text(p.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    subtitle: Text(formatMoney(p.unitPrice,
                                        currencyCode: 'EGP')),
                                    onTap: () => Navigator.of(context).pop(p),
                                  );
                                },
                              ),
              ),
            ]),
          );
        },
      ),
    );
  }
}
