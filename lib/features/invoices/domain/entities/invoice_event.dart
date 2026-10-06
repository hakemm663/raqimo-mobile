/// One step of an invoice's tracking timeline.
///
/// The backend maps all raw DB events to the **client-facing enum** before
/// sending (API contract §C): `sent | delivered | viewed | downloaded | paid`.
///   DB `link_opened`   → client `delivered`
///   DB `pdf_downloaded` → client `downloaded`
/// Owner-preview views are suppressed server-side and never appear here.
///
/// The `viewed` event carries `meta.view_count` in the raw response, but
/// this entity does not yet expose it — add `viewCount` here and update the
/// data source when the presentation needs it.
class InvoiceEvent {
  const InvoiceEvent({
    required this.id,
    required this.type,
    this.channel,
    required this.createdAt,
  });

  final String id;

  /// Client-facing type (§C): sent | delivered | viewed | downloaded | paid.
  /// The backend never returns raw DB labels to this endpoint.
  final String type;

  /// How it happened, when known (whatsapp, email, link, manual).
  final String? channel;
  final DateTime createdAt;
}
