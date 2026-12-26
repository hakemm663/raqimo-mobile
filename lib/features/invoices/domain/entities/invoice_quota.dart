/// Invoice quota returned by GET /invoices/quota.
///
/// Fields match the backend `InvoiceQuota` type (invoices.service.ts):
///   plan        — the business plan identifier (e.g. "free", "pro")
///   used        — invoices created in the current monthly window
///   limit       — plan ceiling; null means unlimited
///   remaining   — limit - used, clamped to 0; null when limit is null
///   windowStart — ISO-8601 start of the current billing window
///   resetsAt    — ISO-8601 date when the counter resets
///
/// Never compute remaining or any derived flag from these values in Dart.
class InvoiceQuota {
  const InvoiceQuota({
    required this.plan,
    required this.used,
    this.limit,
    this.remaining,
    this.windowStart,
    this.resetsAt,
  });

  final String plan;
  final int used;
  final int? limit;
  final int? remaining;
  final String? windowStart;
  final String? resetsAt;

  factory InvoiceQuota.fromJson(Map<String, dynamic> json) => InvoiceQuota(
        plan: json['plan'] as String? ?? '',
        used: (json['used'] as num?)?.toInt() ?? 0,
        limit: (json['limit'] as num?)?.toInt(),
        remaining: (json['remaining'] as num?)?.toInt(),
        windowStart: json['window_start'] as String?,
        resetsAt: json['resets_at'] as String?,
      );
}
