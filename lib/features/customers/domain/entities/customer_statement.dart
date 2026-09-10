import '../../../invoices/domain/entities/invoice_list_item.dart';
import 'customer.dart';

class CustomerTotals {
  final double invoiced;
  final double collected;
  final double outstanding;
  final int invoiceCount;

  const CustomerTotals({
    required this.invoiced,
    required this.collected,
    required this.outstanding,
    required this.invoiceCount,
  });
}

class CustomerStatement {
  final Customer customer;
  final CustomerTotals totals;
  final List<InvoiceListItem> invoices;

  const CustomerStatement({
    required this.customer,
    required this.totals,
    required this.invoices,
  });
}
