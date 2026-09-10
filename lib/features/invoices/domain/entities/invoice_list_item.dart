import 'invoice_status.dart';

class InvoiceListItem {
  final String id;
  final String invoiceNumber;
  final String? customerName;
  final double total;
  final double amountPaid;
  final String currencyCode;
  final InvoiceStatus status;
  final DateTime issuedAt;
  final DateTime? dueAt;

  const InvoiceListItem({
    required this.id,
    required this.invoiceNumber,
    required this.customerName,
    required this.total,
    required this.amountPaid,
    required this.currencyCode,
    required this.status,
    required this.issuedAt,
    required this.dueAt,
  });

  double get outstanding => (total - amountPaid).clamp(0.0, double.infinity);
}
