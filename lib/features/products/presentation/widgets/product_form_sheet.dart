import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/business/business_context.dart';
import '../../../../core/scan/barcode_scanner_page.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/product.dart';
import '../cubit/products_cubit.dart';

/// Sheet for creating or editing a product.
/// Required parameter: [currencyCode].
class ProductFormSheet extends StatefulWidget {
  const ProductFormSheet({
    required this.currencyCode,
    this.existing,
    super.key,
  });

  final String currencyCode;
  final Product? existing;

  @override
  State<ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<ProductFormSheet> {
  String? _nameError;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _costCtrl;
  late final TextEditingController _nameArCtrl;
  late final TextEditingController _vatCtrl;
  late final TextEditingController _thresholdCtrl;
  late final TextEditingController _skuCtrl;
  String? _unit;
  bool _isActive = true;
  bool _trackStock = false;
  bool _showMore = false;

  static const List<String> _units = <String>[
    'unit', 'piece', 'service', 'hour', 'day', 'kg', 'litre',
    'carton', 'box', 'bag', 'basket', 'pallet', 'ton',
  ];

  @override
  void initState() {
    super.initState();
    final Product? p = widget.existing;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _priceCtrl = TextEditingController(
        text: p != null ? p.unitPrice.toStringAsFixed(2) : '');
    _costCtrl = TextEditingController(
        text: p?.costPrice != null ? p!.costPrice!.toStringAsFixed(2) : '');
    _nameArCtrl = TextEditingController(text: p?.nameAr ?? '');
    _vatCtrl = TextEditingController(
        text: p?.vatRate != null ? p!.vatRate!.toStringAsFixed(0) : '');
    _thresholdCtrl = TextEditingController(
        text: p?.lowStockThreshold?.toString() ?? '');
    _skuCtrl = TextEditingController(text: p?.sku ?? '');
    _unit = p?.unit ?? 'piece';
    _isActive = p?.isActive ?? true;
    _trackStock = p?.trackStock ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _costCtrl.dispose();
    _nameArCtrl.dispose();
    _vatCtrl.dispose();
    _thresholdCtrl.dispose();
    _skuCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final AppLocalizations l = AppLocalizations.of(context)!;
    setState(() {
      _nameError =
          _nameCtrl.text.trim().isEmpty ? l.required : null;
    });
    if (_nameError != null) return;
    final double? price =
        double.tryParse(_priceCtrl.text.replaceAll(',', '.'));
    final double? cost = _costCtrl.text.trim().isEmpty
        ? null
        : double.tryParse(_costCtrl.text.replaceAll(',', '.'));
    final double? vat = _vatCtrl.text.trim().isEmpty
        ? null
        : double.tryParse(_vatCtrl.text);
    final int? threshold = _thresholdCtrl.text.trim().isEmpty
        ? null
        : int.tryParse(_thresholdCtrl.text);
    if (price == null) return;

    final Product product = Product(
      id: widget.existing?.id ?? '',
      name: _nameCtrl.text.trim(),
      nameAr:
          _nameArCtrl.text.trim().isEmpty ? null : _nameArCtrl.text.trim(),
      unit: _unit,
      unitPrice: price,
      costPrice: cost,
      vatRate: vat,
      isActive: _isActive,
      timesSold: widget.existing?.timesSold ?? 0,
      totalQty: widget.existing?.totalQty ?? 0,
      totalRevenue: widget.existing?.totalRevenue ?? 0,
      trackStock: _trackStock,
      lowStockThreshold: threshold,
      sku: _skuCtrl.text.trim(),
    );

    final ProductsCubit cubit = context.read<ProductsCubit>();
    if (widget.existing != null) {
      cubit.updateProduct(widget.existing!.id, product);
    } else {
      cubit.createProduct(product);
    }
    Navigator.of(context).pop();
  }

  Future<void> _scan() async {
    final String? code = await BarcodeScannerPage.readOne(context);
    if (code != null && mounted) _skuCtrl.text = code;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return ListView(
      padding: EdgeInsets.fromLTRB(
          16, 20, 16, MediaQuery.viewInsetsOf(context).bottom + 20),
      shrinkWrap: true,
      children: <Widget>[
        Text(
          widget.existing != null
              ? l.editProduct
              : l.addFirstProductAction,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 20),
        RqField(
          label: l.productsTitle,
          controller: _nameCtrl,
          errorText: _nameError,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 12),
        RqMoneyField(
          label: l.unitPrice,
          controller: _priceCtrl,
          currency: widget.currencyCode,
        ),
        const SizedBox(height: 12),
        RqSelect<String>(
          label: l.productsUnitLabel,
          value: _unit,
          options: _units
              .map((String u) => RqSelectOption<String>(value: u, label: u))
              .toList(),
          onChanged: (String v) => setState(() => _unit = v),
        ),
        const SizedBox(height: 12),
        RqMoneyField(
          label: l.costPriceOptional,
          controller: _costCtrl,
          currency: widget.currencyCode,
          hint: l.costPriceHint,
        ),
        const SizedBox(height: 12),
        RqField(
          label: l.productsBarcode,
          controller: _skuCtrl,
          textDirection: TextDirection.ltr,
          suffix: IconButton(
            tooltip: l.scanTitle,
            onPressed: _scan,
            icon: const Icon(Icons.qr_code_scanner_rounded),
          ),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => setState(() => _showMore = !_showMore),
          icon: Icon(_showMore
              ? Icons.expand_less_rounded
              : Icons.expand_more_rounded),
          label: Text(l.productsMoreSection),
          style:
              TextButton.styleFrom(alignment: AlignmentDirectional.centerStart),
        ),
        if (_showMore) ...<Widget>[
          const SizedBox(height: 4),
          RqField(
            label: l.productsNameAr,
            controller: _nameArCtrl,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 12),
          RqField(
            label: l.productsVatRate,
            controller: _vatCtrl,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            value: _trackStock,
            onChanged: (bool v) => setState(() => _trackStock = v),
            title: Text(l.productsTrackStock),
            contentPadding: EdgeInsets.zero,
          ),
          if (_trackStock) ...<Widget>[
            const SizedBox(height: 8),
            RqField(
              label: l.productsLowStockThreshold,
              controller: _thresholdCtrl,
              keyboardType: TextInputType.number,
            ),
          ],
          const SizedBox(height: 12),
          SwitchListTile(
            value: _isActive,
            onChanged: (bool v) => setState(() => _isActive = v),
            title: Text(l.productsTitle),
            subtitle: Text(_isActive ? 'Active' : l.productsInactive),
            contentPadding: EdgeInsets.zero,
          ),
        ],
        const SizedBox(height: 20),
        RqButton.primary(
          label: l.saveProduct,
          onPressed: _submit,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Helper so callers can pass [currencyCode] from context (not getIt).
String resolveProductCurrency(BuildContext context) =>
    getIt<BusinessContextCubit>().currencyCode;
