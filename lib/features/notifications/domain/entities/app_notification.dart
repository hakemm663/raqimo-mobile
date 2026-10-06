/// One row of the owner's notification inbox — a real event the backend
/// recorded (a customer opened an invoice, a payment was recorded, …).
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.titleEn,
    required this.titleAr,
    required this.bodyEn,
    required this.bodyAr,
    required this.createdAt,
    this.readAt,
    this.invoiceId,
    this.invoiceNumber,
  });

  final String id;

  /// invoice_viewed | payment_received | overdue_alert | overdue_digest |
  /// installment_due | subscription_activated | account_health | …
  final String type;
  final String titleEn;
  final String titleAr;
  final String bodyEn;
  final String bodyAr;
  final DateTime createdAt;
  final DateTime? readAt;
  final String? invoiceId;
  final String? invoiceNumber;

  bool get isRead => readAt != null;

  AppNotification markRead(DateTime at) => AppNotification(
        id: id,
        type: type,
        titleEn: titleEn,
        titleAr: titleAr,
        bodyEn: bodyEn,
        bodyAr: bodyAr,
        createdAt: createdAt,
        readAt: readAt ?? at,
        invoiceId: invoiceId,
        invoiceNumber: invoiceNumber,
      );
}
