import '../../domain/entities/proposal.dart';

/// Numbers arrive as a number or, for decimals, as text.
double _num(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
DateTime? _time(dynamic v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;

/// A plain day must not move with the time zone.
DateTime? _day(dynamic v) => v is String && v.length >= 10 ? DateTime.tryParse(v.substring(0, 10)) : null;
String? _text(dynamic v) => v is String && v.trim().isNotEmpty ? v : null;
Map<String, dynamic> _map(dynamic v) => v is Map<String, dynamic> ? v : const <String, dynamic>{};

String _dayToApi(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// The row is snake_case, but its lines were saved the way the app sends them.
Proposal proposalFromJson(Map<String, dynamic> j) {
  final Map<String, dynamic> customer = _map(j['customer']);
  final Map<String, dynamic> deal = _map(j['deal']);
  return Proposal(
    id: j['id'] as String,
    number: j['proposal_number'] as String? ?? '',
    title: j['title'] as String? ?? '',
    status: ProposalStatus.of(j['status'] as String?),
    currency: j['currency'] as String? ?? 'EGP',
    lines: <ProposalLine>[
      for (final dynamic row in j['line_items'] as List<dynamic>? ?? const <dynamic>[])
        ProposalLine(
          description: _map(row)['description'] as String? ?? '',
          descriptionAr: _text(_map(row)['descriptionAr']),
          quantity: _num(_map(row)['quantity']),
          unitPrice: _num(_map(row)['unitPrice']),
          productId: _map(row)['productId'] as String?,
        ),
    ],
    subtotal: _num(j['subtotal']),
    discount: _num(j['discount']),
    total: _num(j['total']),
    createdAt: _time(j['created_at']) ?? DateTime.now(),
    validUntil: _day(j['valid_until']),
    notes: _text(j['notes']),
    sentAt: _time(j['sent_at']),
    answeredAt: _time(j['responded_at']),
    invoiceId: j['converted_invoice_id'] as String?,
    customerId: customer['id'] as String?,
    customerName: _text(customer['name']),
    customerPhone: _text(customer['phone']),
    dealId: deal['id'] as String?,
    dealTitle: _text(deal['title']),
  );
}

/// An edit may clear a field, so it sends null; a new one leaves it out.
Map<String, dynamic> proposalToJson(ProposalDraft d, {required bool isNew}) => <String, dynamic>{
      'title': d.title.trim(),
      if (isNew && d.currency != null) 'currency': d.currency,
      if (d.discount > 0 || !isNew) 'discount': d.discount,
      if (d.customerId != null || !isNew) 'customerId': d.customerId,
      if (d.dealId != null || !isNew) 'dealId': d.dealId,
      if (d.validUntil != null || !isNew) 'validUntil': d.validUntil == null ? null : _dayToApi(d.validUntil!),
      if ((d.notes ?? '').trim().isNotEmpty || !isNew) 'notes': d.notes?.trim(),
      'items': <Map<String, dynamic>>[
        for (final ProposalLine l in d.lines)
          <String, dynamic>{
            'description': l.description.trim(),
            if (l.descriptionAr != null) 'descriptionAr': l.descriptionAr,
            'quantity': l.quantity,
            'unitPrice': l.unitPrice,
            if (l.productId != null) 'productId': l.productId,
          },
      ],
    };
