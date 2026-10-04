import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/l10n/tr.dart';
import 'invoice_detail_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../customers/presentation/pages/customers_list_page.dart';
import '../../domain/entities/invoice_line_item.dart';
import '../cubit/create_invoice_cubit.dart';
import '../cubit/create_invoice_state.dart';

class CreateInvoicePage extends StatelessWidget {
  const CreateInvoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CreateInvoiceCubit>(
      create: (_) => getIt<CreateInvoiceCubit>(),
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
    return Scaffold(
      appBar: RaqimoAppBar(title: context.tr('New invoice', 'فاتورة جديدة')),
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
          final CreateInvoiceCubit cubit = context.read<CreateInvoiceCubit>();
          final bool submitting = state.submission is FormSubmitting;
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                _SectionCard(
                  title: context.tr('Customer', 'العميل'),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person_outline),
                    title: Text(state.customer?.name ??
                        context.tr('Select a customer', 'اختر عميلًا')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _pickCustomer(context),
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: context.tr('Currency', 'العملة'),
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
                  title: context.tr('Items', 'البنود'),
                  trailing: TextButton.icon(
                    onPressed: () => _addItem(context),
                    icon: const Icon(Icons.add),
                    label: Text(context.tr('Add item', 'إضافة بند')),
                  ),
                  child: state.items.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(context.tr(
                              'No items yet — add at least one to continue.',
                              'لا بنود بعد — أضف بندًا واحدًا على الأقل.')),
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
                  title: context.tr('Discount & VAT', 'الخصم والضريبة'),
                  child: Column(
                    children: <Widget>[
                      TextFormField(
                        initialValue: state.discount == 0
                            ? ''
                            : state.discount.toString(),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: context.tr(
                              'Discount (${state.currencyCode})',
                              'الخصم (${state.currencyCode})'),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onChanged: (String v) =>
                            cubit.setDiscount(double.tryParse(v) ?? 0),
                      ),
                      if (state.vatRate > 0)
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(context.tr(
                              'Add VAT (${_pct(state.vatRate)}%)',
                              'إضافة ضريبة (${_pct(state.vatRate)}%)')),
                          subtitle: Text(context.tr(
                              'Your business rate — change it in Business profile',
                              'نسبة نشاطك — غيّرها من ملف النشاط')),
                          value: state.applyVat,
                          onChanged: cubit.toggleVat,
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            context.tr(
                                'No VAT is added. To charge VAT, set your rate in Business profile.',
                                'لا تُضاف ضريبة. لفرض ضريبة، حدّد نسبتك في ملف النشاط.'),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: context.tr('Due date', 'تاريخ الاستحقاق'),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined),
                    title: Text(
                      state.dueAt == null
                          ? context.tr('No due date', 'بدون تاريخ استحقاق')
                          : DateFormat.yMMMd(context.isArabic ? 'ar' : 'en')
                              .format(state.dueAt!),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _pickDueDate(context),
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: context.tr('Notes (optional)', 'ملاحظات (اختياري)'),
                  child: TextFormField(
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: context.tr('Payment terms, thank-you note…',
                          'شروط الدفع، رسالة شكر…'),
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
                        _TotalsRow(context.tr('Subtotal', 'المجموع'),
                            state.subtotal, state.currencyCode),
                        if (state.discount > 0)
                          _TotalsRow(context.tr('Discount', 'الخصم'),
                              -state.discount, state.currencyCode),
                        if (state.applyVat)
                          _TotalsRow(context.tr('VAT', 'الضريبة'), state.tax,
                              state.currencyCode),
                        const Divider(),
                        _TotalsRow(context.tr('Total', 'الإجمالي'), state.total,
                            state.currencyCode,
                            emphasize: true),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed:
                      (!state.canSubmit || submitting) ? null : cubit.submit,
                  child: submitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(context.tr('Create invoice', 'إنشاء الفاتورة')),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('Next you can share it by link, WhatsApp or PDF.',
                      'بعدها يمكنك مشاركتها برابط أو واتساب أو PDF.'),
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

  void _submit() {
    setState(() => _submitted = true);
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(
        InvoiceLineItem(
          description: _description.text.trim(),
          quantity: double.parse(_quantity.text),
          unitPrice: double.parse(_unitPrice.text),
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
                  Text(context.tr('Add item', 'إضافة بند'),
                      style: theme.textTheme.titleLarge),
                  const SizedBox(height: 20),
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
                          labelText: context.tr('Description', 'الوصف'),
                          hintText:
                              context.tr('e.g. Consulting', 'مثال: استشارات'),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onFieldSubmitted: (_) => _qtyFocus.requestFocus(),
                        validator: (String? v) =>
                            (v == null || v.trim().isEmpty)
                                ? context.tr('Required', 'مطلوب')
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
                            labelText: context.tr('Qty', 'الكمية'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onFieldSubmitted: (_) => _priceFocus.requestFocus(),
                          validator: (String? v) =>
                              (double.tryParse(v ?? '') ?? 0) <= 0
                                  ? context.tr('Enter qty', 'أدخل الكمية')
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
                            labelText: context.tr('Unit price', 'سعر الوحدة'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onFieldSubmitted: (_) => _submit(),
                          validator: (String? v) =>
                              (double.tryParse(v ?? '') ?? -1) < 0
                                  ? context.tr('Enter price', 'أدخل السعر')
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
                        context.tr('Line total: ', 'إجمالي البند: ') +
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
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(context.tr('Cancel', 'إلغاء')),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: _submit,
                          child: Text(context.tr('Add', 'إضافة')),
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
