import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/widgets/line_form.dart' show plainText;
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
  State<InvoiceRecordPaymentSheet> createState() => _InvoiceRecordPaymentSheetState();
}

class _InvoiceRecordPaymentSheetState extends State<InvoiceRecordPaymentSheet> {
  late final TextEditingController _amount = TextEditingController(text: plainText(widget.invoice.outstanding));
  final TextEditingController _reference = TextEditingController();
  PaymentMethod _method = PaymentMethod.instapay;
  DateTime _paidAt = DateTime.now();

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    super.dispose();
  }

  String _money(double v) => formatMoney(v, currencyCode: widget.invoice.currency);

  static IconData _icon(PaymentMethod m) => switch (m) {
        PaymentMethod.instapay => Icons.bolt_rounded,
        PaymentMethod.bankTransfer => Icons.account_balance_outlined,
        PaymentMethod.wallet => Icons.account_balance_wallet_outlined,
        PaymentMethod.cash => Icons.payments_outlined,
        PaymentMethod.card => Icons.credit_card_rounded,
        PaymentMethod.cheque => Icons.edit_document,
        PaymentMethod.other => Icons.more_horiz_rounded,
      };

  void _submit(double amount) {
    final String reference = _reference.text.trim();
    Navigator.of(context).pop(PaymentFormResult(
      amount: amount,
      method: _method,
      paidAt: _paidAt,
      reference: reference.isEmpty ? null : reference,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool ar = l.localeName == 'ar';
    final double amount = numberOf(_amount) ?? 0;
    final double owed = widget.invoice.outstanding;
    final bool tooMuch = amount > owed + 0.005;
    const SizedBox gap = SizedBox(height: AppSpacing.lg);
    return SingleChildScrollView(
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Text(
          '${l.recordPaymentSubtitle(widget.invoice.invoiceNumber)} · ${l.stillOwed} ${_money(owed)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        gap,
        RqMoneyField(
          controller: _amount,
          label: l.amountReceived,
          currency: widget.invoice.currency,
          errorText: tooMuch ? l.moreThanOwed(_money(owed)) : null,
          onChanged: (_) => setState(() {}),
        ),
        gap,
        Text(l.howPaid, style: AppTextStyles.bodyStrong),
        const SizedBox(height: AppSpacing.sm),
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
          for (final PaymentMethod m in PaymentMethod.values)
            RqChip(
              icon: _icon(m),
              label: ar ? m.labelAr : m.label,
              selected: _method == m,
              onTap: () => setState(() => _method = m),
            ),
        ]),
        gap,
        RqDatePicker(
          label: l.salPaidOn,
          valueLabel: formatDate(_paidAt),
          initialDate: _paidAt,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
          doneLabel: l.done,
          onChanged: (DateTime d) => setState(() => _paidAt = d),
        ),
        gap,
        RqField(
          controller: _reference,
          label: l.reference,
          hint: l.referenceHint,
          inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(120)],
        ),
        gap,
        RqButton.primary(
          label: amount > 0 ? '${l.savePayment} · ${_money(amount)}' : l.savePayment,
          onPressed: amount > 0 && !tooMuch ? () => _submit(amount) : null,
        ),
      ]),
    );
  }
}
