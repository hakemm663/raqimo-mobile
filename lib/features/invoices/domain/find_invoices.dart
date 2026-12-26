import 'entities/invoice_list_item.dart';
import 'entities/invoice_status.dart';

/// Quick views of the invoice list. "Late" follows the due day, also when the
/// stored status still says "sent".
enum InvoiceFilter { all, open, late, paid, draft }

/// Invoices of one [filter] whose number or customer holds [query].
List<InvoiceListItem> findInvoices(
  List<InvoiceListItem> all,
  DateTime today, {
  InvoiceFilter filter = InvoiceFilter.all,
  String query = '',
}) {
  final String q = query.trim().toLowerCase();
  return <InvoiceListItem>[
    for (final InvoiceListItem i in all)
      if (switch (filter) {
            InvoiceFilter.all => true,
            InvoiceFilter.open => i.isOpen,
            InvoiceFilter.late => i.isLateOn(today),
            InvoiceFilter.paid => i.status == InvoiceStatus.paid,
            InvoiceFilter.draft => i.status == InvoiceStatus.draft,
          } &&
          (q.isEmpty ||
              i.invoiceNumber.toLowerCase().contains(q) ||
              (i.customerName?.toLowerCase().contains(q) ?? false)))
        i,
  ];
}
