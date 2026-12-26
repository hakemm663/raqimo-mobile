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

  /// Lifecycle permissions computed by the backend (the database enforces the
  /// same rules). Defaults keep older payloads working.
  final bool canVoid;
  final bool canRecordPayment;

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
    this.canVoid = false,
    this.canRecordPayment = false,
  });

  double get outstanding => (total - amountPaid).clamp(0.0, double.infinity);

  bool get isDraft => status == InvoiceStatus.draft;

  /// Every issued, non-void invoice has a public link — overdue and partly
  /// paid ones are exactly the ones worth re-sharing as a reminder.
  /// DB statuses: draft | sent | partial | paid | overdue | void (→ voided).
  /// `cancelled` is not a DB value (contract §A); the check is removed.
  bool get isShareable => status != InvoiceStatus.draft && status != InvoiceStatus.voided;

  /// True when the invoice still has money owed (sent, partly paid, or already
  /// marked overdue by the backend cron).
  bool get isOpen => switch (status) {
        InvoiceStatus.sent ||
        InvoiceStatus.partial ||
        InvoiceStatus.overdue =>
          true,
        _ => false,
      };

  /// Open and past its due calendar day — mirrors InvoiceListItem.isLateOn so
  /// the rule is identical across the list and detail views.
  bool isLateOn(DateTime day) {
    final DateTime? due = dueDate;
    if (!isOpen || due == null) return false;
    return DateTime(due.year, due.month, due.day)
        .isBefore(DateTime(day.year, day.month, day.day));
  }
}
