/// One row of the manager "needs attention" / home "Today" list: a thing that
/// needs an action now (overdue invoice, unassigned task, deal to bill, leave
/// to decide, onboarding gap, …). The backend ranks these urgent-first and
/// writes the copy in both languages; the client only routes the tap.
class AttentionItem {
  const AttentionItem({
    required this.id,
    required this.kind,
    required this.severity,
    required this.count,
    required this.titleEn,
    required this.titleAr,
    required this.bodyEn,
    required this.bodyAr,
    this.route,
    this.params = const <String, dynamic>{},
    this.createdAt,
  });

  /// Stable id for this attention row — also the dedupe key on the home list.
  final String id;

  /// What this is about: `overdue_invoices` | `unassigned_tasks` |
  /// `deals_to_bill` | `stale_deals` | `overdue_followups` | `leave_to_decide`
  /// | `onboarding_gaps` | … Used to pick an icon; branch on this, never on
  /// the title text.
  final String kind;

  /// `high` | `medium` | `low` (urgent first in the list).
  final String severity;

  /// How many underlying items this row stands for (e.g. 3 overdue invoices).
  final int count;

  final String titleEn;
  final String titleAr;
  final String bodyEn;
  final String bodyAr;

  /// Where the single action button goes (an app route key), null if none.
  final String? route;

  /// Route arguments (e.g. a filter). Opaque to this layer.
  final Map<String, dynamic> params;

  final DateTime? createdAt;

  bool get isUrgent => severity == 'high';
}
