/// Mirrors the Postgres `invoice_status` enum (supabase/schema.sql).
enum InvoiceStatus {
  draft,
  sent,
  partial,
  paid,
  overdue,
  cancelled,
  voided;

  static InvoiceStatus fromDb(String value) => switch (value) {
        'void' => InvoiceStatus.voided,
        _ => InvoiceStatus.values.firstWhere(
            (InvoiceStatus s) => s.name == value,
            orElse: () => InvoiceStatus.draft,
          ),
      };
}
