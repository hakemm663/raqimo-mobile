// Pure domain — no Flutter imports.
import 'invoice_list_item.dart';
import 'invoice_status.dart';

/// The result of grouping invoices for the Sales / Invoices tab.
class InvoiceGroups {
  const InvoiceGroups({
    required this.needsAction,
    required this.waitingForPayment,
    required this.paid,
    required this.totalOwed,
    required this.totalLate,
    required this.businessCurrency,
  });

  /// Late first (oldest due → newest), then due within 7 calendar days,
  /// then drafts.
  final List<InvoiceListItem> needsAction;

  /// Open invoices with due date more than 7 days away, or no due date.
  final List<InvoiceListItem> waitingForPayment;

  /// Paid, cancelled and any other terminal non-void invoices, newest first.
  final List<InvoiceListItem> paid;

  /// Total outstanding for [isOpen] invoices in the business currency.
  final double totalOwed;

  /// Total outstanding for late invoices in the business currency.
  final double totalLate;

  /// Currency used for the totals (the business default).
  final String businessCurrency;
}

/// Group [invoices] into sections for the Sales Invoices tab.
///
/// [today] is the current date; only the calendar day part is used (time is
/// ignored), matching the same rule as [InvoiceListItem.isLateOn].
///
/// [businessCurrency] is the owner's default currency code.  Only invoices
/// that share this code are summed in the financial totals; invoices in other
/// currencies are still listed but excluded from the totals so amounts are
/// never mixed across currencies.
///
/// Every non-voided invoice appears in exactly one section:
///  1. [InvoiceGroups.needsAction]      — late | due ≤ 7 days | draft
///  2. [InvoiceGroups.waitingForPayment] — other open
///  3. [InvoiceGroups.paid]             — everything else (paid / cancelled …)
InvoiceGroups groupInvoices(
  List<InvoiceListItem> invoices,
  DateTime today,
  String businessCurrency,
) {
  // Calendar-day anchor: strip the time portion so comparisons are day-precise.
  final DateTime todayDay = DateTime(today.year, today.month, today.day);

  // Active = non-voided.
  final List<InvoiceListItem> active = invoices
      .where((InvoiceListItem i) => i.status != InvoiceStatus.voided)
      .toList();

  // ── Section 1: Needs action ───────────────────────────────────────────────

  // Late: isOpen AND past due date (calendar day).
  final List<InvoiceListItem> late = active
      .where((InvoiceListItem i) => i.isLateOn(today))
      .toList()
    ..sort((InvoiceListItem a, InvoiceListItem b) =>
        (a.dueAt ?? today).compareTo(b.dueAt ?? today));

  // Due within 7 calendar days: open, not late, dueAt ≤ today + 7d.
  final List<InvoiceListItem> dueSoon = active
      .where((InvoiceListItem i) {
        if (!i.isOpen || i.isLateOn(today) || i.dueAt == null) return false;
        final DateTime dueDay =
            DateTime(i.dueAt!.year, i.dueAt!.month, i.dueAt!.day);
        return dueDay.difference(todayDay).inDays <= 7;
      })
      .toList()
    ..sort((InvoiceListItem a, InvoiceListItem b) =>
        a.dueAt!.compareTo(b.dueAt!));

  // Drafts: awaiting sending.
  final List<InvoiceListItem> drafts = active
      .where((InvoiceListItem i) => i.status == InvoiceStatus.draft)
      .toList();

  // needsAction is the union; each group is disjoint by definition.
  final List<InvoiceListItem> needsAction = <InvoiceListItem>[
    ...late,
    ...dueSoon,
    ...drafts,
  ];

  // ── Section 2: Waiting for payment ───────────────────────────────────────

  // Open, not late, and due date > 7 days away (or no due date).
  final List<InvoiceListItem> waitingForPayment = active
      .where((InvoiceListItem i) {
        if (!i.isOpen || i.isLateOn(today)) return false;
        if (i.dueAt == null) return true; // no due date → waiting
        final DateTime dueDay =
            DateTime(i.dueAt!.year, i.dueAt!.month, i.dueAt!.day);
        return dueDay.difference(todayDay).inDays > 7;
      })
      .toList()
    ..sort((InvoiceListItem a, InvoiceListItem b) =>
        (a.dueAt ?? today).compareTo(b.dueAt ?? today));

  // ── Section 3: Paid / finalised ──────────────────────────────────────────

  // Every active invoice not covered by sections 1 or 2.
  final Set<String> covered = <String>{
    for (final InvoiceListItem i in needsAction) i.id,
    for (final InvoiceListItem i in waitingForPayment) i.id,
  };
  final List<InvoiceListItem> paid = active
      .where((InvoiceListItem i) => !covered.contains(i.id))
      .toList()
    ..sort((InvoiceListItem a, InvoiceListItem b) =>
        (b.paidAt ?? b.issuedAt).compareTo(a.paidAt ?? a.issuedAt));

  // ── Totals (business currency only) ──────────────────────────────────────

  final double totalOwed = active
      .where((InvoiceListItem i) =>
          i.isOpen && i.currencyCode == businessCurrency)
      .fold<double>(0, (double s, InvoiceListItem i) => s + i.outstanding);

  final double totalLate = active
      .where((InvoiceListItem i) =>
          i.isLateOn(today) && i.currencyCode == businessCurrency)
      .fold<double>(0, (double s, InvoiceListItem i) => s + i.outstanding);

  return InvoiceGroups(
    needsAction: needsAction,
    waitingForPayment: waitingForPayment,
    paid: paid,
    totalOwed: totalOwed,
    totalLate: totalLate,
    businessCurrency: businessCurrency,
  );
}
