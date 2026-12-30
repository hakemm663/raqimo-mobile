import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/widgets/product_picker_sheet.dart';
import '../../domain/purchasing.dart';
import '../../domain/purchasing_usecases.dart';
import 'count_field.dart';

/// Null when it was closed without saving.
Future<Supplier?> showSupplierForm(BuildContext context, {Supplier? supplier}) {
  final AppLocalizations l = AppLocalizations.of(context)!;
  return RqSheet.show<Supplier>(
    context: context,
    title: supplier == null ? l.supNew : l.supEdit,
    builder: (_) => _SupplierForm(supplier),
  );
}

/// What one product costs at this supplier. True when it was saved.
Future<bool> showSupplierProduct(BuildContext context, String supplierId, {SupplierProduct? product}) async =>
    await RqSheet.show<bool>(
      context: context,
      title: AppLocalizations.of(context)!.supProduct,
      builder: (_) => _ProductForm(supplierId, product),
    ) ??
    false;

class _SupplierForm extends StatefulWidget {
  const _SupplierForm(this.supplier);
  final Supplier? supplier;

  @override
  State<_SupplierForm> createState() => _SupplierFormState();
}

class _SupplierFormState extends State<_SupplierForm> {
  late final TextEditingController _name = TextEditingController(text: widget.supplier?.name);
  late final TextEditingController _contact = TextEditingController(text: widget.supplier?.contactName);
  late final TextEditingController _phone = TextEditingController(text: widget.supplier?.phone);
  late final TextEditingController _email = TextEditingController(text: widget.supplier?.email);
  late final TextEditingController _terms = TextEditingController(text: widget.supplier?.paymentTerms);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[_name, _contact, _phone, _email, _terms]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (_name.text.trim().isEmpty) return setState(() => _error = l.supNameNeeded);
    setState(() {
      _saving = true;
      _error = null;
    });
    final Either<Failure, Supplier> r = await getIt<SaveSupplier>()(
      (
        name: _name.text,
        contactName: _contact.text,
        phone: localDigits(_phone.text),
        email: _email.text,
        paymentTerms: _terms.text,
      ),
      id: widget.supplier?.id,
    );
    if (!mounted) return;
    r.fold(
      (Failure f) => setState(() {
        _saving = false;
        _error = failureText(l, f);
      }),
      (Supplier s) => Navigator.of(context).pop(s),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      RqField(controller: _name, label: l.supName, inputFormatters: maxLength(160)),
      gap,
      RqField(
        controller: _phone,
        label: l.supPhone,
        keyboardType: TextInputType.phone,
        textDirection: TextDirection.ltr,
        inputFormatters: maxLength(40),
      ),
      gap,
      RqField(controller: _contact, label: l.supContact, inputFormatters: maxLength(160)),
      gap,
      RqField(
        controller: _email,
        label: l.supEmail,
        keyboardType: TextInputType.emailAddress,
        textDirection: TextDirection.ltr,
        inputFormatters: maxLength(160),
      ),
      gap,
      RqField(controller: _terms, label: l.supTerms, inputFormatters: maxLength(200)),
      const SizedBox(height: AppSpacing.lg),
      if (_error != null) RqInlineError(_error!),
      RqButton.primary(label: l.save, loading: _saving, onPressed: _saving ? null : _save),
    ]);
  }
}

class _ProductForm extends StatefulWidget {
  const _ProductForm(this.supplierId, this.product);
  final String supplierId;
  final SupplierProduct? product;

  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  late ({String id, String name})? _product =
      widget.product == null ? null : (id: widget.product!.productId, name: widget.product!.name);
  late final TextEditingController _cost =
      TextEditingController(text: widget.product == null ? null : CountField.write(widget.product!.unitCost));
  late final TextEditingController _days = TextEditingController(text: '${widget.product?.leadDays ?? 3}');
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _cost.dispose();
    _days.dispose();
    super.dispose();
  }

  Future<void> _choose() async {
    final Product? p = await pickProduct(context);
    if (p == null || !mounted) return;
    setState(() {
      _product = (id: p.id, name: p.fullName);
      if (_cost.text.isEmpty && p.costPrice != null) _cost.text = CountField.write(p.costPrice!);
    });
  }

  Future<void> _save() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    setState(() {
      _saving = true;
      _error = null;
    });
    final Either<Failure, Unit> r = await getIt<SetSupplierProduct>()(
      widget.supplierId,
      SupplierProduct(
        productId: _product!.id,
        name: _product!.name,
        unitCost: numberOf(_cost)!,
        leadDays: (numberOf(_days) ?? 3).round().clamp(0, 365),
      ),
    );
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
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    final bool ready = _product != null && numberOf(_cost) != null && !_saving;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      RqCard(
        padding: EdgeInsets.zero,
        child: RqListRow(
          leading: const RqIconTile(icon: Icons.inventory_2_outlined, color: AppColors.brandBlue),
          title: _product == null ? l.stockChooseProduct : isolateText(_product!.name),
          showChevron: widget.product == null,
          onTap: widget.product == null && !_saving ? _choose : null,
        ),
      ),
      gap,
      RqMoneyField(
        controller: _cost,
        currency: getIt<BusinessContextCubit>().currencyCode,
        label: l.nwpCost,
        onChanged: (_) => setState(() {}),
      ),
      gap,
      RqField(
        controller: _days,
        label: l.supDays,
        keyboardType: TextInputType.number,
        inputFormatters: numberInput(decimals: 0),
      ),
      const SizedBox(height: AppSpacing.lg),
      if (_error != null) RqInlineError(_error!),
      RqButton.primary(label: l.save, loading: _saving, onPressed: ready ? _save : null),
    ]);
  }
}
