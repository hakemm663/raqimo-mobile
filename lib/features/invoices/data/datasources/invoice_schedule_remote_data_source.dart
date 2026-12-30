import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_line_item.dart';
import '../../domain/entities/invoice_schedule.dart';
import '../../domain/entities/invoice_status.dart';

/// /recurring-invoices (recurring-invoices.controller.ts). Rows come as the
/// database names them, the body goes as the DTO names it.
class InvoiceScheduleRemoteDataSource {
  const InvoiceScheduleRemoteDataSource(this._c);
  final BackendApiClient _c;

  Future<List<InvoiceSchedule>> all() async => <InvoiceSchedule>[
        for (final dynamic r
            in unwrapList(await _c.get('/recurring-invoices', query: const <String, String?>{'limit': '100'})))
          scheduleFromJson(r as Map<String, dynamic>),
      ];

  Future<InvoiceSchedule> one(String id) async =>
      scheduleFromJson(await _c.get('/recurring-invoices/$id') as Map<String, dynamic>);

  Future<void> repeat(Invoice i, ScheduleTerms t) async => _c.post('/recurring-invoices', body: scheduleBody(i, t));

  Future<void> pause(String id, {required bool paused}) async =>
      _c.patch('/recurring-invoices/$id', body: <String, dynamic>{'status': paused ? 'paused' : 'active'});

  Future<void> remove(String id) async => _c.delete('/recurring-invoices/$id');
}

String _day(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
double _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;

Map<String, dynamic> scheduleBody(Invoice i, ScheduleTerms t) => <String, dynamic>{
      'customerId': i.customer!.id,
      'name': t.name.trim(),
      'items': <Map<String, dynamic>>[
        for (final InvoiceLineItem x in linesOf(i))
          <String, dynamic>{
            if (x.productId != null) 'productId': x.productId,
            'description': x.description,
            if (x.descriptionAr != null) 'descriptionAr': x.descriptionAr,
            'quantity': x.quantity,
            'unitPrice': x.unitPrice,
          },
      ],
      'frequency': t.every.name,
      'startDate': _day(t.start),
      if (t.end case final DateTime end) 'endDate': _day(end),
      'issueAs': t.draftFirst ? 'draft' : 'sent',
      'dueDays': t.dueDays,
      'currency': i.currency,
      'vatRate': i.vatRate,
      'discountAmount': i.discountAmount,
      if (i.notes?.trim().isNotEmpty ?? false) 'notes': i.notes,
    };

InvoiceSchedule scheduleFromJson(Map<String, dynamic> j) => InvoiceSchedule(
      id: j['id'] as String,
      name: j['name'] as String? ?? '',
      every:
          RepeatEvery.values.firstWhere((RepeatEvery e) => e.name == j['frequency'], orElse: () => RepeatEvery.monthly),
      interval: (j['interval_count'] as num?)?.toInt() ?? 1,
      start: DateTime.parse(j['start_date'] as String),
      next: DateTime.parse(j['next_run_date'] as String),
      end: DateTime.tryParse(j['end_date'] as String? ?? ''),
      status: ScheduleStatus.values
          .firstWhere((ScheduleStatus s) => s.name == j['status'], orElse: () => ScheduleStatus.active),
      made: (j['occurrences'] as num?)?.toInt() ?? 0,
      draftFirst: j['issue_as'] == 'draft',
      dueDays: (j['due_days'] as num?)?.toInt() ?? 0,
      customerName: (j['customer'] as Map<String, dynamic>?)?['name'] as String?,
      failed: (j['last_error'] as String?)?.isNotEmpty ?? false,
      items: <InvoiceLineItem>[
        for (final dynamic x in j['items'] as List<dynamic>? ?? const <dynamic>[])
          InvoiceLineItem(
            description: (x as Map<String, dynamic>)['description'] as String? ?? '',
            descriptionAr: x['description_ar'] as String?,
            quantity: _d(x['quantity']),
            unitPrice: _d(x['unit_price']),
          ),
      ],
      invoices: <ScheduledInvoice>[
        for (final dynamic x in j['invoices'] as List<dynamic>? ?? const <dynamic>[])
          (
            id: (x as Map<String, dynamic>)['id'] as String,
            number: x['invoice_number'] as String? ?? '',
            status: InvoiceStatus.fromDb(x['status'] as String? ?? 'draft'),
            total: _d(x['total']),
            currency: x['currency'] as String? ?? 'EGP',
            issued: DateTime.parse(x['issue_date'] as String),
          ),
      ],
    );
