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

  /// When the final payment was recorded (populated only for paid invoices).
  final DateTime? paidAt;

  /// The last thing that happened to it: the raw kind of the server, and when.
  final ({String type, DateTime at})? lastEvent;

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
    this.paidAt,
    this.lastEvent,
  });

  double get outstanding => (total - amountPaid).clamp(0.0, double.infinity);

  /// Issued and still waiting for money.
  bool get isOpen =>
      outstanding > 0 &&
      switch (status) {
        InvoiceStatus.sent || InvoiceStatus.partial || InvoiceStatus.overdue => true,
        InvoiceStatus.draft || InvoiceStatus.paid || InvoiceStatus.cancelled || InvoiceStatus.voided => false,
      };

  /// Open and past its due day. The stored status can still say "sent", so
  /// the due date decides, the same way the reports count late money.
  bool isLateOn(DateTime day) {
    final DateTime? due = dueAt;
    if (!isOpen || due == null) return false;
    return DateTime(due.year, due.month, due.day).isBefore(DateTime(day.year, day.month, day.day));
  }
}
