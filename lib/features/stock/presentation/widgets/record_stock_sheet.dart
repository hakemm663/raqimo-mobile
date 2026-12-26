import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/widgets/product_glyph.dart';
import '../../../products/presentation/widgets/product_picker_sheet.dart';
import '../../domain/entities/stock.dart';
import '../../domain/usecases/stock_usecases.dart';

/// Stock came in, came back, or was counted. True when it was saved.
Future<bool> showRecordStock(BuildContext context, {Product? product}) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final bool saved = await RqSheet.show<bool>(
        context: context,
        title: l.stockRecord,
        builder: (_) => _RecordStock(product: product),
      ) ??
      false;
  if (saved && context.mounted) AppSnackbar.success(context, l.stockSaved);
  return saved;
}

class _RecordStock extends StatefulWidget {
  const _RecordStock({this.product});
  final Product? product;

  @override
  State<_RecordStock> createState() => _RecordStockState();
}

class _RecordStockState extends State<_RecordStock> {
  final TextEditingController _qty = TextEditingController();
  final TextEditingController _batch = TextEditingController();
  final TextEditingController _cost = TextEditingController();
  final TextEditingController _note = TextEditingController();
  late Product? _product = widget.product;
  StockReason _reason = StockReason.purchase;
  DateTime? _expires;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[_qty, _batch, _cost, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _counting => _reason == StockReason.adjustment;

  /// Received goods of this product need an expiry date.
  bool get _asBatch => _reason == StockReason.purchase && (_product?.trackBatches ?? false);

  String? _text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _choose() async {
    final Product? p = await pickProduct(context);
    if (p != null && mounted) {
      setState(() {
        _product = p;
        _error = null;
      });
    }
  }

  Future<void> _save() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Product p = _product!;
    final double qty = numberOf(_qty)!;
    if (_asBatch && _expires == null) return setState(() => _error = l.expiryDateRequired);
    if (_counting && qty == (p.stockQty ?? 0)) return setState(() => _error = l.stockSameCount);
    setState(() {
      _saving = true;
      _error = null;
    });
    final RecordStock record = getIt<RecordStock>();
    final String? note = _text(_note);
    final Either<Failure, Unit> r = switch (_reason) {
      _ when _asBatch => await getIt<ReceiveBatches>()(<ReceiveBatchItem>[
          ReceiveBatchItem(
              productId: p.id,
              quantity: qty,
              expires: _expires!,
              number: _text(_batch),
              cost: numberOf(_cost),
              note: note),
        ]),
      StockReason.adjustment => await record.counted(p.id, counted: qty, inStock: p.stockQty ?? 0, note: note),
      StockReason.customerReturn => await record.returned(p.id, qty, note: note),
      _ => await record.received(p.id, qty, note: note),
    };
    if (!mounted) return;
    r.fold(
      (Failure f) => setState(() {
        _saving = false;
        _error = failureText(l, f);
      }),
      (_) => Navigator.of(context).pop(true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Product? p = _product;
    final bool counted = p != null && (p.trackStock == true || p.trackBatches);
    final double? qty = numberOf(_qty);
    final bool ready = qty != null && (_counting || qty > 0);
    final double now = p?.stockQty ?? 0;
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: <Widget>[
      RqCard(
        padding: EdgeInsets.zero,
        child: RqListRow(
          leading: p == null
              ? const RqIconTile(icon: Icons.inventory_2_outlined, color: AppColors.warning)
              : ProductGlyphTile(name: p.name, imageUrl: p.imageUrl, size: 40),
          title: p == null ? l.stockChooseProduct : isolateText(p.fullName),
          subtitle: counted ? l.stockNow(formatNumber(now)) : null,
          // Opened for one product: that is the one.
          showChevron: widget.product == null,
          onTap: widget.product == null && !_saving ? _choose : null,
        ),
      ),
      if (p != null && !counted) ...<Widget>[
        gap,
        Text(l.stockNotTracked, style: AppTextStyles.body),
      ],
      if (counted) ...<Widget>[
        gap,
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
          for (final (StockReason r, String label) in <(StockReason, String)>[
            (StockReason.purchase, l.stockReasonPurchase),
            (StockReason.customerReturn, l.stockReasonReturn),
            (StockReason.adjustment, l.stockReasonAdjust),
          ])
            RqChip(
              label: label,
              selected: r == _reason,
              onTap: () => setState(() {
                _reason = r;
                _error = null;
              }),
            ),
        ]),
        gap,
        RqField(
          controller: _qty,
          label: _counting ? l.stockQtyCounted : l.stockQtyIn,
          hint: _counting ? formatNumber(now) : '0',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: numberInput(decimals: 3),
          onChanged: (_) => setState(() => _error = null),
        ),
        if (ready && !_counting) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(l.stockWillBe(formatNumber(now + qty)), style: AppTextStyles.caption),
        ],
        if (_asBatch) ...<Widget>[
          gap,
          RqDatePicker(
            label: l.expiryDate,
            valueLabel: _expires == null ? null : formatDate(_expires!),
            initialDate: _expires,
            firstDate: DateUtils.dateOnly(DateTime.now()),
            doneLabel: l.done,
            onChanged: (DateTime d) => setState(() {
              _expires = d;
              _error = null;
            }),
          ),
          gap,
          RqField(controller: _batch, label: l.stockBatchNumber),
          gap,
          RqField(
            controller: _cost,
            label: l.costPriceOptional,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: numberInput(),
          ),
        ],
        gap,
        RqField(controller: _note, label: l.notesOptional),
        const SizedBox(height: AppSpacing.lg),
        if (_error != null) RqInlineError(_error!),
        RqButton.primary(label: l.save, loading: _saving, onPressed: ready ? _save : null),
      ],
    ]);
  }
}
