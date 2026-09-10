import 'invoice_customer.dart';
import 'invoice_item.dart';
import 'invoice_status.dart';

class Invoice {
  final String id;
  final String invoiceNumber;
  final InvoiceStatus status;
  final String currency;
  final DateTime issueDate;
  final DateTime? dueDate;
  final double subtotal;
  final double discountAmount;
  final double vatRate;
  final double vatAmount;
  final double total;
  final double amountPaid;
  final String? notes;
  final String? publicShareToken;
  final DateTime createdAt;
  final DateTime updatedAt;
  final InvoiceCustomer? customer;
  final List<InvoiceItem> items;

  const Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.status,
    required this.currency,
    required this.issueDate,
    this.dueDate,
    required this.subtotal,
    required this.discountAmount,
    required this.vatRate,
    required this.vatAmount,
    required this.total,
    required this.amountPaid,
    this.notes,
    this.publicShareToken,
    required this.createdAt,
    required this.updatedAt,
    this.customer,
    required this.items,
  });

  double get outstanding => (total - amountPaid).clamp(0.0, double.infinity);
  bool get isShareable => status == InvoiceStatus.sent || status == InvoiceStatus.paid;
}
