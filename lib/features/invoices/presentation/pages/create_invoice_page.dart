import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../l10n/app_localizations.dart';
import 'invoice_detail_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../../core/widgets/raqimo_button.dart';
import '../../../customers/domain/entities/customer.dart';
import '../../../customers/presentation/pages/customers_list_page.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/pages/products_page.dart';
import '../../domain/entities/invoice_line_item.dart';
import '../cubit/create_invoice_cubit.dart';
import '../cubit/create_invoice_state.dart';

class CreateInvoicePage extends StatelessWidget {
  const CreateInvoicePage({this.prefilledCustomer, super.key});

  /// When set, the invoice form opens with this customer already selected.
  final Customer? prefilledCustomer;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CreateInvoiceCubit>(
      create: (_) {
        final CreateInvoiceCubit cubit = getIt<CreateInvoiceCubit>();
        if (prefilledCustomer != null) {
          cubit.setCustomer(prefilledCustomer!);
        }
        return cubit;
      },
      child: const _CreateInvoiceView(),
    );
  }
}

class _CreateInvoiceView extends StatelessWidget {
  const _CreateInvoiceView();

  Future<void> _pickCustomer(BuildContext context) async {
    final CreateInvoiceCubit cubit = context.read<CreateInvoiceCubit>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomersListPage(onSelect: cubit.setCustomer),
      ),
    );
  }

  Future<void> _addItem(BuildContext context) async {
    final CreateInvoiceCubit cubit = context.read<CreateInvoiceCubit>();
    final InvoiceLineItem? item = await showModalBottomSheet<InvoiceLineItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddItemSheet(currencyCode: cubit.state.currencyCode),
    );
    if (item != null) cubit.addItem(item);
  }

  Future<void> _pickDueDate(BuildContext context) async {
    final CreateInvoiceCubit cubit = context.read<CreateInvoiceCubit>();
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: DateTime.now().add(const Duration(days: 14)),
    );
    if (picked != null) cubit.setDueAt(picked);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RaqimoAppBar(title: l.newInvoice),
      body: BlocConsumer<CreateInvoiceCubit, CreateInvoiceState>(
        listener: (BuildContext context, CreateInvoiceState state) {
          if (state.submission is FormFailure) {
            AppSnackbar.error(
                context, (state.submission as FormFailure).message);
          } else if (state.submission is FormSuccess) {
            // Straight to the invoice so the owner can share it right away.
            final created = context.read<CreateInvoiceCubit>().createdInvoice;
            if (created != null) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                    builder: (_) => InvoiceDetailPage(invoiceId: created.id)),
                result: true,
              );
            } else {
              Navigator.of(context).pop(true);
            }
          }
        },
        builder: (BuildContext context, CreateInvoiceState state) {
          final AppLocalizations bl = AppLocalizations.of(context)!;
          final String locale = Localizations.localeOf(context).languageCode;
          final CreateInvoiceCubit cubit = context.read<CreateInvoiceCubit>();
          final bool submitting = state.submission is FormSubmitting;
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                _SectionCard(
                  title: bl.customer,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person_outline),
                    title: Text(state.customer?.name ?? bl.selectCustomer),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _pickCustomer(context),
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: bl.currency,
                  child: DropdownButtonFormField<String>(
                    initialValue: state.currencyCode,
                    items: supportedCurrencies
                        .map((String c) =>
                            DropdownMenuItem<String>(value: c, child: Text(c)))
                        .toList(growable: false),
                    onChanged: (String? c) {
                      if (c != null) cubit.setCurrency(c);
                    },
                    decoration: const InputDecoration(border: InputBorder.none),
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: bl.items,
                  trailing: TextButton.icon(
                    onPressed: () => _addItem(context),
                    icon: const Icon(Icons.add),
                    label: Text(bl.addItem),
                  ),
                  child: state.items.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(bl.noItemsYet),
                        )
                      : Column(
                          children: <Widget>[
                            for (int i = 0; i < state.items.length; i++)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(state.items[i].description),
                                subtitle: Text(
                                  '${state.items[i].quantity.toStringAsFixed(state.items[i].quantity.truncateToDouble() == state.items[i].quantity ? 0 : 2)} × '
                                  '${formatMoney(state.items[i].unitPrice, currencyCode: state.currencyCode)}',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(formatMoney(state.items[i].lineTotal,
                                        currencyCode: state.currencyCode)),
                                    IconButton(
                                      icon: const Icon(Icons.close, size: 18),
                                      onPressed: () => cubit.removeItemAt(i),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: bl.discountAndVat,
                  child: Column(
                    children: <Widget>[
                      TextFormField(
                        initialValue: state.discount == 0
                            ? ''
                            : state.discount.toString(),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: bl.discountCurrency(state.currencyCode),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onChanged: (String v) =>
                            cubit.setDiscount(double.tryParse(v) ?? 0),
                      ),
                      if (state.vatRate > 0)
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(bl.addVatToggleTitle(_pct(state.vatRate))),
                          subtitle: Text(bl.vatBusinessRateNote),
                          value: state.applyVat,
                          onChanged: cubit.toggleVat,
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            bl.noVatNote,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: bl.dueDate,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined),
                    title: Text(
                      state.dueAt == null
                          ? bl.noDueDate
                          : DateFormat.yMMMd(locale).format(state.dueAt!),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _pickDueDate(context),
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: bl.notesOptional,
                  child: TextFormField(
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: bl.notesHint,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onChanged: cubit.setNotes,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: <Widget>[
                        _TotalsRow(bl.subtotal, state.subtotal,
                            state.currencyCode),
                        if (state.discount > 0)
                          _TotalsRow(bl.discount, -state.discount,
                              state.currencyCode),
                        if (state.applyVat)
                          _TotalsRow(bl.vat, state.tax, state.currencyCode),
                        const Divider(),
                        _TotalsRow(bl.total, state.total, state.currencyCode,
                            emphasize: true),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                RaqimoButton.filled(
                  onPressed:
                      (!state.canSubmit || submitting) ? null : cubit.submit,
                  label: bl.createInvoice,
                  loading: submitting,
                ),
                const SizedBox(height: 4),
                Text(
                  bl.createInvoiceNote,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _TotalsRow extends StatelessWidget {
  const _TotalsRow(this.label, this.amount, this.currencyCode,
      {this.emphasize = false});

  final String label;
  final double amount;
  final String currencyCode;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = emphasize
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: style),
          Text(formatMoney(amount, currencyCode: currencyCode), style: style),
        ],
      ),
    );
  }
}

/// Common product descriptions shown as quick-pick suggestions (EN + AR).
const List<String> _kProductSuggestions = <String>[
  'Consulting',
  'Design work',
  'Development',
  'Delivery',
  'Maintenance',
  'Support',
  'Training',
  'استشارات',
  'تصميم',
  'برمجة',
  'توصيل',
  'صيانة',
  'دعم فني',
];

/// Bottom-sheet item editor. Replaces the old `AlertDialog.adaptive`, which on
/// iOS built a CupertinoAlertDialog with no Material ancestor and threw
/// "No Material widget found" for the TextFormFields (the red error box that
/// made invoices impossible to create).
class _AddItemSheet extends StatefulWidget {
  const _AddItemSheet({required this.currencyCode});

  final String currencyCode;

  @override
  State<_AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<_AddItemSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Controllers and focus nodes are created in State, never in build().
  final TextEditingController _description = TextEditingController();
  final TextEditingController _quantity = TextEditingController(text: '1');
  final TextEditingController _unitPrice = TextEditingController();

  final FocusNode _qtyFocus = FocusNode();
  final FocusNode _priceFocus = FocusNode();

  double _lineTotal = 0;
  bool _submitted = false;
  Product? _pickedProduct;

  @override
  void initState() {
    super.initState();
    _quantity.addListener(_recalc);
    _unitPrice.addListener(_recalc);
  }

  void _recalc() {
    final double qty = double.tryParse(_quantity.text) ?? 0;
    final double price = double.tryParse(_unitPrice.text) ?? 0;
    final double total = qty * price;
    if (total != _lineTotal) setState(() => _lineTotal = total);
  }

  Future<void> _openProductPicker() async {
    final Product? product = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const ProductPickerSheet(),
    );
    if (product != null) {
      setState(() => _pickedProduct = product);
      _description.text = product.name;
      _unitPrice.text = product.unitPrice.toStringAsFixed(2);
      _recalc();
    }
  }

  void _submit() {
    setState(() => _submitted = true);
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(
        InvoiceLineItem(
          description: _description.text.trim(),
          quantity: double.parse(_quantity.text),
          unitPrice: double.parse(_unitPrice.text),
          productId: _pickedProduct?.id,
          costPrice: _pickedProduct?.costPrice,
        ),
      );
    }
  }

  @override
  void dispose() {
    _description.dispose();
    _quantity.dispose();
    _unitPrice.dispose();
    _qtyFocus.dispose();
    _priceFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    // Shift content above the keyboard without a layout jump.
    final double bottomPadding = MediaQuery.viewInsetsOf(context).bottom;
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Material(
        // Material ancestor guarantees TextFormField / InputDecoration render
        // correctly inside the sheet on every platform.
        color: theme.colorScheme.surface,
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
                          color:
                              theme.colorScheme.onSurfaceVariant.withAlpha(76),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                  Text(l.addItem, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  // ── Pick a saved product (fills description + price) ───
                  OutlinedButton.icon(
                    onPressed: _openProductPicker,
                    icon: const Icon(Icons.inventory_2_outlined, size: 18),
                    label: Text(l.pickSavedProduct),
                    style: OutlinedButton.styleFrom(
                      alignment: AlignmentDirectional.centerStart,
                    ),
                  ),
                  if (_pickedProduct != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        _pickedProduct!.name,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Autocomplete<String>(
                    optionsBuilder: (TextEditingValue value) {
                      if (value.text.isEmpty) {
                        return const Iterable<String>.empty();
                      }
                      return _kProductSuggestions.where(
                        (String s) =>
                            s.toLowerCase().contains(value.text.toLowerCase()),
                      );
                    },
                    onSelected: (String selection) {
                      _description.text = selection;
                      _description.selection =
                          TextSelection.collapsed(offset: selection.length);
                      _qtyFocus.requestFocus();
                    },
                    fieldViewBuilder: (
                      BuildContext context,
                      TextEditingController fieldController,
                      FocusNode fieldFocusNode,
                      VoidCallback onFieldSubmitted,
                    ) {
                      // Keep our controller in sync with the Autocomplete's so
                      // validation and submit read the correct value.
                      fieldController.addListener(() {
                        if (fieldController.text != _description.text) {
                          _description.text = fieldController.text;
                        }
                      });
                      return TextFormField(
                        controller: fieldController,
                        focusNode: fieldFocusNode,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l.itemDescription,
                          hintText: l.itemDescriptionHint,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onFieldSubmitted: (_) => _qtyFocus.requestFocus(),
                        validator: (String? v) =>
                            (v == null || v.trim().isEmpty)
                                ? l.required
                                : null,
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _quantity,
                          focusNode: _qtyFocus,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: l.qty,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onFieldSubmitted: (_) => _priceFocus.requestFocus(),
                          validator: (String? v) =>
                              (double.tryParse(v ?? '') ?? 0) <= 0
                                  ? l.enterQty
                                  : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: _unitPrice,
                          focusNode: _priceFocus,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: l.unitPrice,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onFieldSubmitted: (_) => _submit(),
                          validator: (String? v) =>
                              (double.tryParse(v ?? '') ?? -1) < 0
                                  ? l.enterPrice
                                  : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_lineTotal > 0)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        l.lineTotal +
                            formatMoney(_lineTotal,
                                currencyCode: widget.currencyCode),
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.primary),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Row(
                    children: <Widget>[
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
                          label: l.add,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _pct(double r) =>
    r == r.truncateToDouble() ? r.toStringAsFixed(0) : r.toStringAsFixed(1);
