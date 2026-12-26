import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/scan/barcode_scanner_page.dart';
import '../../../../core/shell/rq_brand_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../products/domain/catalog.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/domain/usecases/product_usecases.dart';
import '../../../products/presentation/widgets/variant_chooser.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/pos_shift.dart';
import '../../domain/repositories/pos_repository.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/pos_sale_cubit.dart';
import '../cubit/pos_sale_state.dart';
import '../cubit/pos_shift_cubit.dart';
import '../cubit/pos_shift_state.dart';
import '../cubit/returns_cubit.dart';
import '../widgets/returns_sheet.dart';
import '../widgets/sale_done_sheet.dart';
import '../widgets/sale_sheet.dart';
import '../widgets/shift_views.dart';
import '../widgets/till_parts.dart';

/// The till: open the shift, scan or tap to sell, close the shift.
class CashierPage extends StatelessWidget {
  const CashierPage({super.key});

  static const String routeName = '/pos/cashier';

  @visibleForTesting
  static Widget buildForTest({required PosShiftCubit shift, required PosSaleCubit sale, required CartCubit cart}) =>
      MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<PosShiftCubit>.value(value: shift),
          BlocProvider<PosSaleCubit>.value(value: sale),
          BlocProvider<CartCubit>.value(value: cart),
        ],
        child: const _View(),
      );

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<PosShiftCubit>(create: (_) => getIt<PosShiftCubit>()..load()),
          BlocProvider<PosSaleCubit>(create: (_) => getIt<PosSaleCubit>()),
          BlocProvider<CartCubit>(create: (_) => getIt<CartCubit>()..load()),
        ],
        child: const _View(),
      );
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String currency = getIt<BusinessContextCubit>().currencyCode;
    final PosShiftCubit cubit = context.read<PosShiftCubit>();
    return Scaffold(
      // The cashier's first tab; for an owner, a page opened from Work.
      appBar: BottomBarInset.isTab(context) ? RqBrandBar(title: l.posCashier) : RqAppBar(title: l.posCashier),
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<PosShiftCubit, PosShiftState>(
          builder: (BuildContext context, PosShiftState state) => switch (state) {
            PosShiftLoading() => const Padding(
                padding: AppSpacing.page,
                child: Align(alignment: Alignment.topCenter, child: RqSkeleton(height: 220, radius: 20))),
            PosShiftFailed(:final Failure failure) => RqErrorState(
                title: l.posShiftLoadError,
                message: failureText(l, failure),
                offline: failure is NetworkFailure,
                retryLabel: l.retry,
                onRetry: cubit.load,
              ),
            PosShiftClosed(:final PosShift? last) => last == null
                ? OpenShiftView(currency: currency)
                : ShiftSummary(shift: last, currency: currency, onNew: cubit.startNew),
            PosShiftOpen(:final PosShift shift) => _Till(shift: shift, currency: currency),
          },
        ),
      ),
    );
  }
}

class _Till extends StatefulWidget {
  const _Till({required this.shift, required this.currency});
  final PosShift shift;
  final String currency;

  @override
  State<_Till> createState() => _TillState();
}

class _TillState extends State<_Till> {
  final TextEditingController _search = TextEditingController();
  Catalog? _catalog;
  Failure? _failure;
  String? _collection;

  CartCubit get _cart => context.read<CartCubit>();
  double get _vat => getIt<BusinessContextCubit>().defaultVatRate;

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    if (_failure != null) setState(() => _failure = null);
    final Either<Failure, Catalog> r = await getIt<GetCatalog>()();
    if (!mounted) return;
    // A refresh that fails keeps the products already on screen.
    setState(() => r.fold((Failure f) => _failure = _catalog == null ? f : null, (Catalog c) => _catalog = c));
  }

  /// Adds the product, asking for the size or colour when it has some.
  /// Null when the person closed the question.
  Future<ScanResult?> _ringUp(BuildContext on, Product product) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<Product> variants = _catalog?.variantsOf(product) ?? const <Product>[];
    final Product? item = variants.isEmpty
        ? product
        : await chooseVariant(on, style: product, variants: variants, currency: widget.currency);
    if (item == null || !mounted) return null;
    final String name = isolateText(item.fullName);
    if (!_cart.add(CartLine.of(item))) return (ok: false, message: l.scanNoMore(name));
    final int count = _cart.cart.lines.firstWhere((CartLine x) => x.productId == item.id).quantity;
    return (ok: true, message: l.scanAdded(name, formatNumber(count)));
  }

  Future<void> _tap(Product p) async {
    final ScanResult? r = await _ringUp(context, p);
    if (r != null && !r.ok && mounted) AppSnackbar.error(context, r.message);
  }

  Future<void> _scan() => BarcodeScannerPage.open(context, (String code) async {
        final AppLocalizations l = AppLocalizations.of(context)!;
        final Product? p = _catalog?.byCode(code);
        if (p == null) return (ok: false, message: l.scanUnknown(isolateText(code)));
        // The question about size opens above the camera, not under it.
        return await _ringUp(context, p) ?? (ok: false, message: l.scanHint);
      });

  /// Enter in the search field. A USB or Bluetooth reader types the code there.
  Future<void> _submit(String text) async {
    final Product? p = _catalog?.byCode(text);
    if (p == null) return;
    setState(_search.clear);
    await _tap(p);
  }

  void _addByHand() => RqSheet.show<void>(
        context: context,
        title: AppLocalizations.of(context)!.posAddItem,
        builder: (_) => _AddItemSheet(onAdd: _cart.add),
      );

  Future<void> _openSale() async {
    final PosSaleParams? p = await showSaleSheet(context, currency: widget.currency, vat: _vat);
    if (p != null && mounted) await context.read<PosSaleCubit>().sell(p);
  }

  Future<void> _returns() async {
    final ExchangeDraft? x = await showReturns(context, cubit: getIt<ReturnsCubit>(), shopName: _shopName);
    if (!mounted) return;
    if (x != null) _cart.setExchange(x);
    _refresh(); // a refund moves stock and drawer cash
  }

  void _refresh() {
    _loadCatalog();
    context.read<PosShiftCubit>().load(quiet: true);
  }

  String get _shopName {
    final BusinessContextState s = getIt<BusinessContextCubit>().state;
    return s is BusinessContextLoaded ? s.businessName : 'Raqimo';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocConsumer<PosSaleCubit, PosSaleState>(
      listener: (BuildContext ctx, PosSaleState s) {
        if (s is! PosSaleSuccess) return;
        _cart.clear();
        _refresh();
        RqSheet.show<void>(
            context: ctx, builder: (_) => SaleDoneSheet(done: s, currency: widget.currency, shopName: _shopName));
      },
      builder: (BuildContext ctx, PosSaleState sale) {
        final PosSaleCubit cubit = ctx.read<PosSaleCubit>();
        void startOver() {
          cubit.reset();
          _cart.clear();
          _refresh();
        }

        if (sale is PosSalePaymentUnconfirmed) return _PaymentCheckingView(cubit: cubit, onReset: startOver);
        if (sale is PosSaleOrderUnknown) return _OrderUnknownView(onReset: startOver);
        return Column(children: <Widget>[
          _strip(l),
          if (sale is PosSaleError)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
              child: RqInlineError(failureText(l, sale.failure)),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
            child: Row(children: <Widget>[
              Expanded(
                child: RqField(
                  controller: _search,
                  hint: l.posSearchOrScan,
                  prefixIcon: Icons.search_rounded,
                  textInputAction: TextInputAction.search,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: _submit,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              RqIconChip(
                tooltip: l.scanTitle,
                onTap: _catalog == null ? null : _scan,
                child: const Icon(Icons.qr_code_scanner_rounded),
              ),
            ]),
          ),
          _chips(l),
          Expanded(child: _products(l)),
          BlocBuilder<CartCubit, CartState>(
            builder: (_, CartState c) => c.cart.isEmpty && c.cart.exchange == null
                ? const SizedBox.shrink()
                : _CartBar(
                    cart: c.cart,
                    vat: _vat,
                    currency: widget.currency,
                    busy: sale is PosSaleSending,
                    onOpen: _openSale,
                    onCancelExchange: () => _cart.setExchange(null)),
          ),
        ]);
      },
    );
  }

  Widget _strip(AppLocalizations l) => Padding(
        padding: const EdgeInsetsDirectional.only(start: AppSpacing.lg, end: AppSpacing.xs),
        // Two lines when the text is large.
        child: SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                  Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(color: AppColors.positive, shape: BoxShape.circle)),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                      child: Text(l.posShiftOpenedAtTime(formatTime(widget.shift.openedAt)),
                          style: AppTextStyles.caption)),
                ]),
                Wrap(children: <Widget>[
                  RqButton.ghost(label: l.tillReturns, size: RqButtonSize.small, expand: false, onPressed: _returns),
                  RqButton.ghost(
                    label: l.tillShiftDrawer,
                    size: RqButtonSize.small,
                    expand: false,
                    onPressed: () => RqSheet.show<void>(
                      context: context,
                      title: l.tillShiftDrawer,
                      builder: (_) => ShiftSheet(
                          shift: widget.shift, cubit: context.read<PosShiftCubit>(), currency: widget.currency),
                    ),
                  ),
                ]),
              ],
            )),
      );

  /// Held sales first, then the shop's own groups.
  Widget _chips(AppLocalizations l) => BlocSelector<CartCubit, CartState, int>(
        selector: (CartState s) => s.held.length,
        builder: (BuildContext context, int held) {
          final List<String> groups = _catalog?.collections ?? const <String>[];
          if (held == 0 && groups.isEmpty) return const SizedBox.shrink();
          return Align(
              alignment: AlignmentDirectional.centerStart,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
                child: Row(spacing: AppSpacing.sm, children: <Widget>[
                  if (held > 0)
                    RqChip(
                      label: l.tillHeldCount(formatNumber(held)),
                      icon: Icons.pause_rounded,
                      onTap: () => showHeldSales(context, currency: widget.currency, vat: _vat),
                    ),
                  if (groups.isNotEmpty)
                    for (final String? g in <String?>[null, ...groups])
                      RqChip(
                          label: g ?? l.tillAllProducts,
                          selected: _collection == g,
                          onTap: () => setState(() => _collection = g)),
                ]),
              ));
        },
      );

  Widget _products(AppLocalizations l) {
    if (_failure case final Failure f) {
      return RqErrorState(
          title: l.loadProductsError, message: failureText(l, f), retryLabel: l.retry, onRetry: _loadCatalog);
    }
    final Catalog? catalog = _catalog;
    if (catalog == null) return _ProductGridSkeleton();
    final List<Product> products = catalog.search(_search.text, collection: _collection);
    if (products.isEmpty) {
      return SingleChildScrollView(
        child: RqEmptyState(
          icon: Icons.search_off_rounded,
          title: l.posNoProductsFound,
          actionLabel: l.tillAddByHand,
          onAction: _addByHand,
        ),
      );
    }
    return LayoutBuilder(builder: (BuildContext context, BoxConstraints size) {
      // A photo of 96, then the name and the price at the person's text size.
      final double height = 96 + 20 + MediaQuery.textScalerOf(context).scale(40);
      return RqRefresh(
        onRefresh: _loadCatalog,
        child: GridView.builder(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, pageBottomPadding(context)),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: math.max(2, size.maxWidth ~/ 180),
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
            mainAxisExtent: height,
          ),
          itemCount: products.length,
          itemBuilder: (_, int i) => _tile(l, catalog, products[i]),
        ),
      );
    });
  }

  Widget _tile(AppLocalizations l, Catalog catalog, Product p) {
    final List<Product> variants = catalog.variantsOf(p);
    final List<Product> sold = variants.isEmpty ? <Product>[p] : variants;
    final bool out = sold.every((Product v) => v.isOutOfStock);
    final Iterable<double> prices = sold.map((Product v) => v.unitPrice);
    final double low = prices.reduce(math.min), high = prices.reduce(math.max);
    // Nothing to say when a size is not counted.
    final bool counted = sold.every((Product v) => v.trackStock == true && v.stockQty != null);
    final double left = counted ? sold.fold(0, (double a, Product v) => a + math.max(0, v.stockQty!)) : 0;
    final bool expired = p.nextExpiry != null && p.nextExpiry!.isBefore(DateUtils.dateOnly(DateTime.now()));
    return RqProductTile(
      name: p.fullName,
      unitPrice: low,
      priceText: high > low ? '${formatNumber(low)} – ${formatMoney(high, currencyCode: widget.currency)}' : null,
      currency: widget.currency,
      unit: variants.isEmpty ? null : l.posVariantCount(formatNumber(variants.length)),
      imageUrl: p.imageUrl ?? variants.map((Product v) => v.imageUrl).nonNulls.firstOrNull,
      outOfStock: out,
      outOfStockLabel: l.posOutOfStock,
      stockLeft: expired ? 0 : (counted && left > 0 ? left.toInt() : null),
      stockLowThreshold: 1 << 30,
      stockLeftLabel: expired ? l.tillExpired : l.tillInStock(formatNumber(left)),
      stockIsLow: expired || sold.every((Product v) => v.isLowStock || v.isOutOfStock),
      onTap: out ? null : () => _tap(p),
    );
  }
}

/// What the sale comes to, always in reach. Tap to finish it.
class _CartBar extends StatelessWidget {
  const _CartBar(
      {required this.cart,
      required this.vat,
      required this.currency,
      required this.busy,
      required this.onOpen,
      required this.onCancelExchange});
  final Cart cart;
  final double vat;
  final String currency;
  final bool busy;
  final VoidCallback onOpen;
  final VoidCallback onCancelExchange;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Widget child;
    if (cart.isEmpty) {
      child = Row(children: <Widget>[
        const Icon(Icons.swap_horiz_rounded, color: AppColors.brandTeal),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text('${l.tillExchangeCredit} · ${formatMoney(cart.exchange!.credit, currencyCode: currency)}',
              style: AppTextStyles.bodyStrong),
        ),
        RqIconChip(tooltip: l.tillCancelExchange, onTap: onCancelExchange, child: const Icon(Icons.close_rounded)),
      ]);
    } else {
      child = RqButton.primary(
        label:
            '${l.tillCurrentSale} (${formatNumber(cart.count)}) · ${formatMoney(cart.due(vat), currencyCode: currency)}',
        icon: Icons.shopping_cart_outlined,
        size: RqButtonSize.large,
        loading: busy,
        onPressed: onOpen,
      );
    }
    return Padding(
      key: const Key('cartBar'),
      // Sits above the floating bottom bar, or the home indicator.
      padding:
          EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, BottomBarInset.of(context) + AppSpacing.sm),
      child: child,
    );
  }
}

class _ProductGridSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
        childAspectRatio: 1.6,
      ),
      itemCount: 8,
      itemBuilder: (_, __) => const RqSkeleton(height: double.infinity),
    );
  }
}

class _PaymentCheckingView extends StatelessWidget {
  final PosSaleCubit cubit;
  final VoidCallback onReset;
  const _PaymentCheckingView({required this.cubit, required this.onReset});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: AppSpacing.page,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          BlocBuilder<PosSaleCubit, PosSaleState>(
            bloc: cubit,
            builder: (_, state) {
              if (state is PosSaleSending) {
                return Column(
                  children: [
                    const CircularProgressIndicator.adaptive(),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l.posCheckingPayment,
                      style: AppTextStyles.title,
                      textAlign: TextAlign.center,
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  const Icon(Icons.hourglass_top_rounded, size: 64, color: AppColors.brandStart),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    l.posPaymentUnconfirmed,
                    style: AppTextStyles.headline,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l.posPaymentUnconfirmedMessage,
                    style: AppTextStyles.body.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xxxl),
                  RqButton.primary(
                    label: l.posRetryPayment,
                    icon: Icons.refresh_rounded,
                    onPressed: cubit.retryCheckout,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  RqButton.secondary(
                    label: l.posResetBasket,
                    onPressed: onReset,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _OrderUnknownView extends StatelessWidget {
  final VoidCallback onReset;
  const _OrderUnknownView({required this.onReset});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: AppSpacing.page,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.help_outline_rounded,
              size: 64, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l.posOrderUnknown,
            style: AppTextStyles.headline,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l.posOrderUnknownMessage,
            style: AppTextStyles.body.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xxxl),
          RqButton.primary(
            label: l.posResetBasket,
            onPressed: onReset,
          ),
        ],
      ),
    );
  }
}

class _AddItemSheet extends StatefulWidget {
  final void Function(CartLine) onAdd;
  const _AddItemSheet({required this.onAdd});

  @override
  State<_AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<_AddItemSheet> {
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');

  @override
  void dispose() {
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final desc = _descCtrl.text.trim();
    final price = moneyOf(_priceCtrl) ?? 0;
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 1;
    if (desc.isEmpty || price <= 0 || qty <= 0) return;
    widget.onAdd(CartLine(
      description: desc,
      quantity: qty,
      unitPrice: price,
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RqField(
          controller: _descCtrl,
          hint: l.posDescription,
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: RqField(
                controller: _priceCtrl,
                hint: l.posUnitPrice,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: moneyInput,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 1,
              child: RqField(
                controller: _qtyCtrl,
                hint: l.posQty,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        RqButton.primary(
          label: l.posAddItem,
          onPressed: _submit,
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}
