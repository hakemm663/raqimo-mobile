import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_item.dart';

/// The link the customer opens, with a copy button.
class InvoiceShareLinkCard extends StatelessWidget {
  const InvoiceShareLinkCard({required this.url, super.key});
  final String url;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    void copy() {
      Clipboard.setData(ClipboardData(text: url));
      AppSnackbar.success(context, l.linkCopied);
    }

    return RqCard(
      padding: EdgeInsets.zero,
      child: RqListRow(
        leading: const RqIconTile(icon: Icons.link_rounded, color: AppColors.brandTeal),
        title: l.tooltipCopyLink,
        subtitle: '\u2066${url.replaceFirst('https://', '')}\u2069',
        showChevron: false,
        trailing: const Icon(Icons.copy_rounded, size: 20),
        onTap: copy,
      ),
    );
  }
}

/// Totals breakdown card: subtotal / discount / VAT / total / paid / outstanding.
class InvoiceTotalsCard extends StatelessWidget {
  const InvoiceTotalsCard({required this.invoice, super.key});
  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqCard(
      child: Column(children: <Widget>[
        _TotalsRow(l.subtotal, invoice.subtotal, invoice.currency),
        if (invoice.discountAmount > 0)
          _TotalsRow(l.discount, invoice.discountAmount, invoice.currency,
              // \u2066…\u2069 = LTR isolate: keeps "-EGP 500" left-to-right in AR
              amountOverride: '\u2066-${formatMoney(invoice.discountAmount, currencyCode: invoice.currency)}\u2069'),
        if (invoice.vatRate > 0)
          _TotalsRow(l.vatWithRate(formatNumber(invoice.vatRate.round())), invoice.vatAmount, invoice.currency),
        const Divider(height: 20),
        _TotalsRow(l.total, invoice.total, invoice.currency, bold: true),
        if (invoice.amountPaid > 0) ...<Widget>[
          _TotalsRow(l.paid, invoice.amountPaid, invoice.currency, color: AppColors.positive),
          _TotalsRow(l.stillOwed, invoice.outstanding, invoice.currency,
              color: invoice.isLateOn(DateTime.now()) ? AppColors.warning : null, bold: true),
        ],
      ]),
    );
  }
}

class _TotalsRow extends StatelessWidget {
  const _TotalsRow(this.label, this.amount, this.currency, {this.color, this.bold = false, this.amountOverride});
  final String label;
  final double amount;
  final String currency;
  final Color? color;
  final bool bold;

  /// Pre-formatted string that replaces the auto-formatted amount (e.g. for
  /// negative values that need a leading minus before the currency code).
  final String? amountOverride;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: bold ? FontWeight.w600 : null,
          color: color,
        );
    final String display = amountOverride ?? formatMoney(amount, currencyCode: currency);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Flexible(child: Text(label, style: style, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 16),
          Text(display, style: style),
        ],
      ),
    );
  }
}

/// Small spinner used in the app bar while share/pdf is loading.
class InvoiceLoadingChip extends StatelessWidget {
  const InvoiceLoadingChip({super.key});
  @override
  Widget build(BuildContext context) => const RqIconChipFace(
        child: SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
}

/// The lines of the invoice, one card.
class InvoiceItemsContent extends StatelessWidget {
  const InvoiceItemsContent({required this.items, required this.currency, super.key});
  final List<InvoiceItem> items;
  final String currency;

  @override
  Widget build(BuildContext context) => RqGroup(
        title: AppLocalizations.of(context)!.items,
        children: <Widget>[
          for (final InvoiceItem i in items)
            RqListRow(
              leading: const RqIconTile(icon: Icons.inventory_2_outlined, color: AppColors.brandBlue),
              title: isolateText(i.description),
              subtitle: '${formatNumber(i.quantity)} × ${formatMoney(i.unitPrice, currencyCode: currency)}',
              trailingText: formatMoney(i.lineTotal, currencyCode: currency),
            ),
        ],
      );
}

/// What was paid so far, each with a way to take it back.
class InvoicePaymentsContent extends StatelessWidget {
  const InvoicePaymentsContent({required this.payments, required this.onDelete, super.key});
  final List<Payment> payments;
  final void Function(Payment) onDelete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqGroup(title: l.payments, children: <Widget>[
      for (final Payment p in payments)
        RqListRow(
          leading: const RqIconTile(icon: Icons.payments_outlined, color: AppColors.positive),
          title: formatMoney(p.amount, currencyCode: p.currency),
          subtitle: <String>[
            formatDate(p.paidAt),
            if (PaymentMethod.fromWire(p.method) case final PaymentMethod m) l.localeName == 'ar' ? m.labelAr : m.label,
            if (p.reference case final String r when r.isNotEmpty) isolateText(r),
          ].join(' · '),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline_rounded, size: 20),
            tooltip: l.tooltipRemovePayment,
            onPressed: () => onDelete(p),
          ),
        ),
    ]);
  }
}
