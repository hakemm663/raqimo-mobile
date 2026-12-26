import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_customer.dart';
import '../../domain/entities/invoice_item.dart';
import '../cubit/invoice_detail_state.dart';
import '../widgets/invoice_status_chip.dart';

/// Section card: a titled surface that wraps any child.
class InvoiceInfoCard extends StatelessWidget {
  const InvoiceInfoCard({required this.title, required this.child, super.key});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(title,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary)),
        const SizedBox(height: 10),
        child,
      ]),
    );
  }
}

/// Two-line label + value pair used inside info cards.
class InvoiceLabelValue extends StatelessWidget {
  const InvoiceLabelValue({required this.label, required this.value, this.valueColor, super.key});
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 2),
      Text(value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: valueColor)),
    ]);
  }
}

/// Status chip + total amount in one row.
class InvoiceStatusRow extends StatelessWidget {
  const InvoiceStatusRow({required this.invoice, super.key});
  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    return Row(children: <Widget>[
      InvoiceStatusChip(status: invoice.status),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          formatMoney(invoice.total, currencyCode: invoice.currency),
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
          textAlign: TextAlign.end,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ]);
  }
}

/// Amber info banner used for the draft warning.
class InvoiceBanner extends StatelessWidget {
  const InvoiceBanner({required this.icon, required this.text, super.key});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.35)),
      ),
      child: Row(children: <Widget>[
        Icon(icon, color: Colors.amber.shade700, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
      ]),
    );
  }
}

/// A card showing the generated share link with a copy button.
class InvoiceShareLinkCard extends StatelessWidget {
  const InvoiceShareLinkCard({required this.url, super.key});
  final String url;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.brand.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.brand.withValues(alpha: 0.3)),
      ),
      child: Row(children: <Widget>[
        const Icon(Icons.link_outlined, color: AppColors.brand, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(url,
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: AppColors.brand, fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
        ),
        IconButton(
          icon: const Icon(Icons.copy_outlined, size: 18),
          tooltip: AppLocalizations.of(context)!.tooltipCopyLink,
          onPressed: () {
            Clipboard.setData(ClipboardData(text: url));
            AppSnackbar.success(context, AppLocalizations.of(context)!.linkCopied);
          },
        ),
      ]),
    );
  }
}

/// Totals breakdown card: subtotal / discount / VAT / total / paid / outstanding.
class InvoiceTotalsCard extends StatelessWidget {
  const InvoiceTotalsCard({required this.invoice, super.key});
  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(children: <Widget>[
        _TotalsRow(l.subtotal, invoice.subtotal, invoice.currency),
        if (invoice.discountAmount > 0)
          _TotalsRow(l.discount, invoice.discountAmount, invoice.currency,
              // \u2066…\u2069 = LTR isolate: keeps "-EGP 500" left-to-right in AR
              amountOverride:
                  '\u2066-${formatMoney(invoice.discountAmount, currencyCode: invoice.currency)}\u2069'),
        if (invoice.vatRate > 0)
          _TotalsRow(
              l.vatWithRate(formatNumber(invoice.vatRate.round())),
              invoice.vatAmount,
              invoice.currency),
        const Divider(height: 20),
        _TotalsRow(l.total, invoice.total, invoice.currency, bold: true),
        if (invoice.amountPaid > 0) ...<Widget>[
          _TotalsRow(l.paid, invoice.amountPaid, invoice.currency,
              color: AppColors.positive),
          _TotalsRow(l.stillOwed, invoice.outstanding, invoice.currency,
              color: invoice.isLateOn(DateTime.now()) ? AppColors.warning : null,
              bold: true),
        ],
      ]),
    );
  }
}

class _TotalsRow extends StatelessWidget {
  const _TotalsRow(this.label, this.amount, this.currency,
      {this.color, this.bold = false, this.amountOverride});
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
    final String display =
        amountOverride ?? formatMoney(amount, currencyCode: currency);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Flexible(
              child: Text(label, style: style, overflow: TextOverflow.ellipsis)),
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

/// Customer name / company / phone inside an info card.
class InvoiceCustomerContent extends StatelessWidget {
  const InvoiceCustomerContent(
      {required this.customer, required this.locale, super.key});
  final InvoiceCustomer customer;
  final String locale;

  @override
  Widget build(BuildContext context) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            locale == 'ar' && (customer.nameAr?.isNotEmpty ?? false)
                ? customer.nameAr!
                : customer.name,
            style: Theme.of(context).textTheme.titleMedium,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
          if (customer.company != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(customer.company!,
                style: Theme.of(context).textTheme.bodySmall,
                overflow: TextOverflow.ellipsis),
          ],
          if (customer.phone != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(customer.phone!,
                textDirection: TextDirection.ltr,
                style: Theme.of(context).textTheme.bodySmall,
                overflow: TextOverflow.ellipsis),
          ],
        ]);
  }
}

/// Invoice line items list inside an info card.
class InvoiceItemsContent extends StatelessWidget {
  const InvoiceItemsContent(
      {required this.items, required this.currency, super.key});
  final List<InvoiceItem> items;
  final String currency;

  static String _qty(double q) =>
      q == q.truncateToDouble() ? q.toInt().toString() : q.toString();

  @override
  Widget build(BuildContext context) {
    return Column(children: <Widget>[
      for (final InvoiceItem item in items) ...<Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(item.description,
                      overflow: TextOverflow.ellipsis, maxLines: 3),
                  Text(
                    '${_qty(item.quantity)} × ${formatMoney(item.unitPrice, currencyCode: currency)}',
                    style: Theme.of(context).textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ]),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 0,
            child: Text(
              formatMoney(item.lineTotal, currencyCode: currency),
              textAlign: TextAlign.end,
            ),
          ),
        ]),
        if (item != items.last) const Divider(height: 16),
      ],
    ]);
  }
}

/// Payments list (with delete action) inside an info card.
class InvoicePaymentsContent extends StatelessWidget {
  const InvoicePaymentsContent({
    required this.state,
    required this.locale,
    required this.onDelete,
    super.key,
  });
  final InvoiceDetailLoaded state;
  final String locale;
  final void Function(Payment) onDelete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(children: <Widget>[
      for (final Payment p in state.payments)
        ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          leading:
              const Icon(Icons.payments_outlined, color: AppColors.positive),
          title: Text(formatMoney(p.amount, currencyCode: p.currency)),
          subtitle: Text([
            formatDate(p.paidAt),
            if (PaymentMethod.fromWire(p.method) case final PaymentMethod m)
              locale == 'ar' ? m.labelAr : m.label,
            if (p.reference != null && p.reference!.isNotEmpty) p.reference!,
          ].join(' · ')),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            tooltip: l.tooltipRemovePayment,
            onPressed: () => onDelete(p),
          ),
        ),
    ]);
  }
}
