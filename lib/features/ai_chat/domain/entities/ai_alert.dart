/// Severity of a CFO alert, mapped from the backend's string enum.
enum AiAlertSeverity { high, medium, low }

/// One proactive "AI note" from `GET /ai/alerts` — pure Postgres signals
/// (overdue invoices, cash-flow warning, low collection, VAT reminder).
/// Bilingual copy is provided by the backend; the presentation layer picks
/// the field for the active locale.
class AiAlert {
  final String type;
  final AiAlertSeverity severity;
  final String title;
  final String titleAr;
  final String body;
  final String bodyAr;

  /// Optional structured payload (counts, totals, invoice refs) the UI may
  /// use for deep-linking. Kept opaque here.
  final Map<String, dynamic> data;

  const AiAlert({
    required this.type,
    required this.severity,
    required this.title,
    required this.titleAr,
    required this.body,
    required this.bodyAr,
    this.data = const <String, dynamic>{},
  });
}
