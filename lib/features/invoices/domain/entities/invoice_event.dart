/// One step of an invoice's tracking timeline, recorded by the backend:
/// created → sent → delivered (shared) → viewed (the customer opened the
/// link) → paid. Newest first.
class InvoiceEvent {
  const InvoiceEvent({
    required this.id,
    required this.type,
    this.channel,
    required this.createdAt,
  });

  final String id;

  /// created | sent | delivered | opened | viewed | paid | voided | …
  final String type;

  /// How it happened, when known (whatsapp, email, link, manual).
  final String? channel;
  final DateTime createdAt;
}
