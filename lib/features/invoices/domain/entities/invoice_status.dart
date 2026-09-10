/// Mirrors the Postgres `invoice_status` enum (supabase/schema.sql).
enum InvoiceStatus {
  draft,
  sent,
  partial,
  paid,
  overdue,
  cancelled;

  static InvoiceStatus fromDb(String value) => InvoiceStatus.values.firstWhere(
        (InvoiceStatus s) => s.name == value,
        orElse: () => InvoiceStatus.draft,
      );
}
