import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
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
    final InvoiceLineItem? item = await showDialog<InvoiceLineItem>(
      context: context,
      builder: (_) => const _AddItemDialog(),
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
      appBar: const RaqimoAppBar(title: 'New invoice'),
      body: BlocConsumer<CreateInvoiceCubit, CreateInvoiceState>(
        listener: (BuildContext context, CreateInvoiceState state) {
          if (state.submission is FormFailure) {
            final String msg = (state.submission as FormFailure).message;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(msg)));
          } else if (state.submission is FormSuccess) {
            Navigator.of(context).pop(true);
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
                  title: 'Customer',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person_outline),
                    title: Text(state.customer?.name ?? 'Select a customer'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _pickCustomer(context),
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Currency',
                  child: DropdownButtonFormField<String>(
                    initialValue: state.currencyCode,
                    items: supportedCurrencies
                        .map((String c) => DropdownMenuItem<String>(value: c, child: Text(c)))
                        .toList(growable: false),
                    onChanged: (String? c) {
                      if (c != null) cubit.setCurrency(c);
                    },
                    decoration: const InputDecoration(border: InputBorder.none),
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Items',
                  trailing: TextButton.icon(
                    onPressed: () => _addItem(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Add item'),
                  ),
                  child: state.items.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text('No items yet — add at least one to continue.'),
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
                                    Text(formatMoney(state.items[i].lineTotal, currencyCode: state.currencyCode)),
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
                  title: 'Discount & tax',
                  child: Column(
                    children: <Widget>[
                      TextFormField(
                        initialValue: state.discount == 0 ? '' : state.discount.toString(),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Discount (${state.currencyCode})',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onChanged: (String v) => cubit.setDiscount(double.tryParse(v) ?? 0),
                      ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Add tax'),
                        subtitle: const Text('Optional — adds a tax line to the total'),
                        value: state.applyVat,
                        onChanged: cubit.toggleVat,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Due date',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined),
                    title: Text(
                      state.dueAt == null
                          ? 'No due date set'
                          : '${state.dueAt!.year}-${state.dueAt!.month.toString().padLeft(2, '0')}-${state.dueAt!.day.toString().padLeft(2, '0')}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _pickDueDate(context),
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Notes (optional)',
                  child: TextFormField(
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Payment terms, thank-you note, etc.',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
                        _TotalsRow('Subtotal', state.subtotal, state.currencyCode),
                        if (state.discount > 0)
                          _TotalsRow('Discount', -state.discount, state.currencyCode),
                        if (state.applyVat) _TotalsRow('Tax', state.tax, state.currencyCode),
                        const Divider(),
                        _TotalsRow('Total', state.total, state.currencyCode, emphasize: true),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: (!state.canSubmit || submitting) ? null : cubit.submit,
                  child: submitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Create & share invoice'),
                ),
                const SizedBox(height: 4),
                Text(
                  'PDF and WhatsApp sharing come in a later phase — this saves '
                  'the invoice to your account.',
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
  const _TotalsRow(this.label, this.amount, this.currencyCode, {this.emphasize = false});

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

class _AddItemDialog extends StatefulWidget {
  const _AddItemDialog();

  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _quantity = TextEditingController(text: '1');
  final TextEditingController _unitPrice = TextEditingController();

  @override
  void dispose() {
    _description.dispose();
    _quantity.dispose();
    _unitPrice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog.adaptive(
      title: const Text('Add item'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            TextFormField(
              controller: _quantity,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Quantity'),
              validator: (String? v) =>
                  (double.tryParse(v ?? '') ?? 0) <= 0 ? 'Enter a quantity' : null,
            ),
            TextFormField(
              controller: _unitPrice,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Unit price'),
              validator: (String? v) =>
                  (double.tryParse(v ?? '') ?? -1) < 0 ? 'Enter a price' : null,
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(
                InvoiceLineItem(
                  description: _description.text.trim(),
                  quantity: double.parse(_quantity.text),
                  unitPrice: double.parse(_unitPrice.text),
                ),
              );
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
