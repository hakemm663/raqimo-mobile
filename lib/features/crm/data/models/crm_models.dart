import '../../domain/entities/crm.dart';
import '../../domain/entities/sales_overview.dart';

/// Numbers arrive as a number or, for decimals, as text.
double? _num(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v');
DateTime? _time(dynamic v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;

/// A plain day must not move with the time zone.
DateTime? _day(dynamic v) => v is String && v.length >= 10 ? DateTime.tryParse(v.substring(0, 10)) : null;
String? _text(dynamic v) => v is String && v.trim().isNotEmpty ? v : null;
Map<String, dynamic> _map(dynamic v) => v is Map<String, dynamic> ? v : const <String, dynamic>{};

String dayToApi(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

Deal dealFromJson(Map<String, dynamic> j) {
  final DealStage stage = DealStage.of(j['stage'] as String?);
  final Map<String, dynamic> customer = _map(j['customer']);
  final Map<String, dynamic> company = _map(j['company']);
  return Deal(
    id: j['id'] as String,
    title: j['title'] as String? ?? '',
    value: _num(j['value']) ?? 0,
    currency: j['currency_code'] as String? ?? 'EGP',
    stage: stage,
    probability: _num(j['probability'])?.round() ?? stage.chance,
    expectedClose: _day(j['expected_close']),
    wonAt: _time(j['won_at']),
    source: _text(j['source']),
    ownerId: j['owner_user_id'] as String?,
    invoiceId: j['invoice_id'] as String?,
    lostReason: _text(j['lost_reason']),
    customerId: j['customer_id'] as String?,
    customerName: _text(customer['name']),
    customerPhone: _text(customer['phone']),
    companyId: j['company_id'] as String?,
    companyName: _text(company['name']),
  );
}

Map<String, dynamic> dealToJson(DealDraft d, {required bool isNew}) => <String, dynamic>{
      'title': d.title,
      'customerId': d.customerId,
      'companyId': d.companyId,
      'value': d.value,
      // An edit can clear the day; a new deal just leaves it out.
      if (d.expectedClose != null || !isNew)
        'expectedClose': d.expectedClose == null ? null : dayToApi(d.expectedClose!),
      if (d.probability != null) 'probability': d.probability,
    };

CrmActivity activityFromJson(Map<String, dynamic> j) {
  final Map<String, dynamic> customer = _map(j['customer']);
  return CrmActivity(
    id: j['id'] as String,
    kind: ActivityKind.of(j['kind'] as String?),
    title: j['title'] as String? ?? '',
    body: _text(j['body']),
    createdAt: _time(j['created_at']) ?? DateTime.now(),
    dueAt: _time(j['due_at']),
    doneAt: _time(j['done_at']),
    customerId: j['customer_id'] as String?,
    customerName: _text(customer['name']),
    customerPhone: _text(customer['phone']),
    dealId: j['deal_id'] as String?,
    dealTitle: _text(_map(j['deal'])['title']),
    companyName: _text(_map(j['company'])['name']),
    assigneeId: j['assignee_user_id'] as String?,
  );
}

Contact contactFromJson(Map<String, dynamic> j) => Contact(
      id: j['id'] as String,
      name: j['name'] as String? ?? '',
      lifecycle: Lifecycle.of(j['lifecycle_stage'] as String?),
      leadStatus: LeadStatus.of(j['lead_status'] as String?),
      createdAt: _time(j['created_at']) ?? DateTime.now(),
      phone: _text(j['phone']),
      email: _text(j['email']),
      companyId: j['company_id'] as String?,
      company: _text(_map(j['company_ref'])['name']) ?? _text(j['company']),
      source: _text(j['source']),
      ownerId: j['owner_user_id'] as String?,
      estimatedValue: j['estimated_value'] == null ? null : _num(j['estimated_value']),
      lastContactedAt: _time(j['last_contacted_at']),
      notes: _text(j['notes']),
    );

Map<String, dynamic> leadToJson(LeadDraft d, {required bool isNew}) => <String, dynamic>{
      'name': d.name,
      // An empty email is refused by the server; null clears it.
      if (d.email != null || !isNew) 'email': d.email,
      if (d.phone != null || !isNew) 'phone': d.phone ?? '',
      if (d.company != null || !isNew) 'company': d.company ?? '',
      if (d.notes != null || !isNew) 'notes': d.notes ?? '',
      if (d.estimatedValue != null || !isNew) 'estimatedValue': d.estimatedValue,
      if (d.source != null) 'source': d.source,
      if (isNew) ...<String, dynamic>{'lifecycleStage': Lifecycle.lead.api, 'leadStatus': LeadStatus.fresh.api},
    };

SalesOverview salesOverviewFromJson(Map<String, dynamic> j) {
  Iterable<Map<String, dynamic>> rows(String key) =>
      (j[key] as List<dynamic>? ?? const <dynamic>[]).cast<Map<String, dynamic>>();
  return SalesOverview(
    stages: <({DealStage stage, int count, double value})>[
      for (final Map<String, dynamic> r in rows('stages'))
        (
          stage: DealStage.of(r['stage'] as String?),
          count: _num(r['count'])?.round() ?? 0,
          value: _num(r['value']) ?? 0
        ),
    ],
    sources: <({String source, int people, double wonValue})>[
      for (final Map<String, dynamic> r in rows('sources'))
        (
          source: r['source'] as String? ?? 'other',
          people: _num(r['leads'])?.round() ?? 0,
          wonValue: _num(r['wonValue']) ?? 0
        ),
    ]..sort((a, b) => b.people.compareTo(a.people)),
    closingThisMonth: _num(_map(j['pipeline'])['closingThisMonth'])?.round() ?? 0,
  );
}
