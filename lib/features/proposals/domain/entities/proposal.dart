/// draft → sent → accepted → converted (invoiced), or rejected / expired.
/// The server keeps the order; the app only offers the next step.
enum ProposalStatus {
  draft,
  sent,
  accepted,
  rejected,
  expired,
  converted;

  static ProposalStatus of(String? api) => values.firstWhere((ProposalStatus s) => s.name == api, orElse: () => draft);

  /// How many of the four steps are behind it.
  int get steps => switch (this) { draft => 1, sent => 2, accepted => 3, converted => 4, rejected || expired => 0 };
}

class ProposalLine {
  const ProposalLine(
      {required this.description, required this.quantity, required this.unitPrice, this.descriptionAr, this.productId});
  final String description;
  final double quantity;
  final double unitPrice;
  final String? descriptionAr;
  final String? productId;

  double get total => quantity * unitPrice;
}

class Proposal {
  const Proposal({
    required this.id,
    required this.number,
    required this.title,
    required this.status,
    required this.currency,
    required this.lines,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.createdAt,
    this.validUntil,
    this.notes,
    this.sentAt,
    this.answeredAt,
    this.invoiceId,
    this.customerId,
    this.customerName,
    this.customerPhone,
    this.dealId,
    this.dealTitle,
  });

  final String id;
  final String number;
  final String title;
  final ProposalStatus status;
  final String currency;
  final List<ProposalLine> lines;

  /// Worked out by the server. Before VAT, which the invoice adds.
  final double subtotal;
  final double discount;
  final double total;
  final DateTime createdAt;
  final DateTime? validUntil;
  final String? notes;
  final DateTime? sentAt;
  final DateTime? answeredAt;
  final String? invoiceId;
  final String? customerId;
  final String? customerName;
  final String? customerPhone;
  final String? dealId;
  final String? dealTitle;

  /// Days the client still has, while an answer is awaited.
  int? daysLeft(DateTime now) => status != ProposalStatus.sent || validUntil == null
      ? null
      : DateTime.utc(validUntil!.year, validUntil!.month, validUntil!.day)
          .difference(DateTime.utc(now.year, now.month, now.day))
          .inDays;
}

/// What the form sends. Lines without a price are not lines yet.
class ProposalDraft {
  const ProposalDraft({
    required this.title,
    required this.lines,
    this.currency,
    this.discount = 0,
    this.customerId,
    this.dealId,
    this.validUntil,
    this.notes,
  });
  final String title;
  final List<ProposalLine> lines;
  final String? currency;
  final double discount;
  final String? customerId;
  final String? dealId;
  final DateTime? validUntil;
  final String? notes;

  double get subtotal => lines.fold(0, (double t, ProposalLine l) => t + l.total);
  double get total => subtotal - discount;

  /// More discount than work would make the client owe less than nothing.
  bool get discountTooBig => discount > subtotal;
  bool get isReady => title.trim().isNotEmpty && lines.isNotEmpty && !discountTooBig;
}

/// What waits for the client, and what is won but not invoiced, in one currency.
({double waiting, int waitingCount, double toInvoice, int toInvoiceCount}) proposalTotals(
    List<Proposal> all, String currency) {
  double waiting = 0, toInvoice = 0;
  int waitingCount = 0, toInvoiceCount = 0;
  for (final Proposal p in all) {
    if (p.currency != currency) continue;
    if (p.status == ProposalStatus.sent) {
      waiting += p.total;
      waitingCount++;
    } else if (p.status == ProposalStatus.accepted) {
      toInvoice += p.total;
      toInvoiceCount++;
    }
  }
  return (waiting: waiting, waitingCount: waitingCount, toInvoice: toInvoice, toInvoiceCount: toInvoiceCount);
}
