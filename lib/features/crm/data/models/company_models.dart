import '../../domain/entities/company.dart';
import '../../domain/entities/crm.dart';
import 'crm_models.dart';

double _num(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
String? _text(dynamic v) => v is String && v.trim().isNotEmpty ? v : null;
Iterable<Map<String, dynamic>> _rows(dynamic v) =>
    v is List ? v.whereType<Map<String, dynamic>>() : const <Map<String, dynamic>>[];

Company companyFromJson(Map<String, dynamic> j) => Company(
      id: j['id'] as String,
      name: j['name'] as String? ?? '',
      industry: _text(j['industry']),
      website: _text(j['website']),
      phone: _text(j['phone']),
      email: _text(j['email']),
      city: _text(j['city']),
      notes: _text(j['notes']),
      people: _num(j['contacts_count']).round(),
      openDeals: _num(j['open_deals']).round(),
      openValue: _num(j['open_value']),
      wonValue: _num(j['won_value']),
    );

/// `GET /crm/companies/:id` sends no counts, but the rows to count.
CompanyAccount companyAccountFromJson(Map<String, dynamic> j) {
  final Company c = companyFromJson(j);
  final List<Contact> people = _rows(j['contacts']).map(contactFromJson).toList();
  final List<Deal> deals = _rows(j['deals']).map(dealFromJson).toList();
  double sum(bool Function(Deal) which) => deals.where(which).fold(0, (double n, Deal d) => n + d.value);
  return CompanyAccount(
    company: Company(
      id: c.id,
      name: c.name,
      industry: c.industry,
      website: c.website,
      phone: c.phone,
      email: c.email,
      city: c.city,
      notes: c.notes,
      people: people.length,
      openDeals: deals.where((Deal d) => d.stage.isOpen).length,
      openValue: sum((Deal d) => d.stage.isOpen),
      wonValue: sum((Deal d) => d.stage == DealStage.won),
    ),
    people: people,
    deals: deals,
    history: _rows(j['activities']).map(activityFromJson).toList(),
  );
}

/// Every field goes along, so an emptied one is cleared.
Map<String, dynamic> companyToJson(CompanyDraft d) => <String, dynamic>{
      'name': d.name,
      'industry': d.industry ?? '',
      'website': d.website ?? '',
      'phone': d.phone ?? '',
      'email': d.email ?? '',
      'city': d.city ?? '',
      'notes': d.notes ?? '',
    };
