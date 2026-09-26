/// One still-incomplete account-setup step, mirroring the backend
/// `account-health` `missing[]` entries (key + bilingual label).
class ReadinessItem {
  final String key;
  final String labelEn;
  final String labelAr;

  const ReadinessItem({
    required this.key,
    required this.labelEn,
    required this.labelAr,
  });

  /// Locale-resolved label.
  String label({required bool isArabic}) => isArabic ? labelAr : labelEn;
}

/// Account-readiness, taken VERBATIM from the backend
/// `GET /notifications/account-health` (raqimo-backend
/// notifications.service.ts `accountHealth`) — the same endpoint the website
/// (CfoSnapshot.tsx via `getAccountHealth`) uses. Nothing is computed on the
/// client, so mobile shows the identical %, "N of M", and step list as web.
class AccountReadiness {
  final double percent;
  final int completed;
  final int total;

  /// Only the incomplete steps, in the backend's order.
  final List<ReadinessItem> missing;

  const AccountReadiness({
    required this.percent,
    required this.completed,
    required this.total,
    required this.missing,
  });

  /// The first incomplete step (the "next step" nudge), or null when done.
  ReadinessItem? get nextStep => missing.isEmpty ? null : missing.first;
}
