import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/raqimo_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../domain/entities/invoice.dart';

/// Data returned from [InvoiceRecordPaymentSheet] when the owner confirms.
class PaymentFormResult {
  const PaymentFormResult({
    required this.amount,
    required this.method,
    required this.paidAt,
    this.reference,
  });
  final double amount;
  final PaymentMethod method;
  final DateTime paidAt;
  final String? reference;
}

/// Bottom sheet for recording an offline payment against an invoice.
/// Returns a [PaymentFormResult] on confirm, or null on cancel.
class InvoiceRecordPaymentSheet extends StatefulWidget {
  const InvoiceRecordPaymentSheet({required this.invoice, super.key});
  final Invoice invoice;

  @override
  State<InvoiceRecordPaymentSheet> createState() =>
      _InvoiceRecordPaymentSheetState();
}

class _InvoiceRecordPaymentSheetState
    extends State<InvoiceRecordPaymentSheet> {
  late final TextEditingController _amountCtrl = TextEditingController(
      text: widget.invoice.outstanding.toStringAsFixed(2));
  final TextEditingController _refCtrl = TextEditingController();
  PaymentMethod _method = PaymentMethod.instapay;
  DateTime _paidAt = DateTime.now();
  String? _amountError;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final double? amount =
        double.tryParse(_amountCtrl.text.trim().replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      setState(() => _amountError = l.enterValidAmount);
      return;
    }
    if (amount > widget.invoice.outstanding + 0.005) {
      final String max = formatMoney(widget.invoice.outstanding,
          currencyCode: widget.invoice.currency);
      setState(() => _amountError = l.moreThanOwed(max));
      return;
    }
    final String ref = _refCtrl.text.trim();
    Navigator.of(context).pop(PaymentFormResult(
      amount: amount,
      method: _method,
      paidAt: _paidAt,
      reference: ref.isEmpty ? null : ref,
    ));
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _paidAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _paidAt = picked);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final String locale = Localizations.localeOf(context).languageCode;
    return Container(
      padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 18),
          Text(l.recordPayment, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(l.recordPaymentSubtitle(widget.invoice.invoiceNumber),
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 18),
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l.amountReceived,
              prefixText: '${widget.invoice.currency} ',
              errorText: _amountError,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) {
              if (_amountError != null) setState(() => _amountError = null);
            },
          ),
          const SizedBox(height: 16),
          Text(l.howPaid, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final PaymentMethod m in PaymentMethod.values)
                ChoiceChip(
                  label: Text(locale == 'ar' ? m.labelAr : m.label),
                  selected: _method == m,
                  onSelected: (_) => setState(() => _method = m),
                ),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            label: Text(formatDate(_paidAt)),
            onPressed: _pickDate,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _refCtrl,
            maxLength: 120,
            decoration: InputDecoration(
              labelText: l.reference,
              hintText: l.referenceHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          RaqimoButton.filled(onPressed: _submit, label: l.savePayment),
        ]),
      ),
    );
  }
}
