import '../../../../core/api/backend_api_client.dart';
import '../../../../core/api/api_response.dart';
import '../../domain/entities/invoice_event.dart';
import '../../domain/entities/invoice_line_item.dart';
import '../../domain/entities/invoice_quota.dart';
import '../models/invoice_detail_model.dart';
import '../models/invoice_list_item_model.dart';

abstract interface class InvoiceRemoteDataSource {
  Future<List<InvoiceListItemModel>> getInvoices({String? status, int? limit});
  Future<InvoiceDetailModel> getInvoice(String id);
  Future<InvoiceDetailModel> createInvoice({
    String? customerId,
    required String currency,
    required double discountAmount,
    required double vatRate,
    required List<InvoiceLineItem> items,
    String? notes,
    DateTime? dueDate,
    DateTime? issueDate,
  });
  /// Draft → sent. Returns the public link.
  Future<String?> sendInvoice(String id);
  Future<void> voidInvoice(String id);
  Future<String> shareInvoice(String id);
  Future<List<InvoiceEvent>> getTimeline(String id);
  Future<List<int>> downloadPdf(String id);
  /// Records that the owner shared the link (adds "delivered" to the timeline).
  Future<void> recordShared(String id, String channel);

  /// Sends a payment reminder to the customer.
  /// [channel] must be one of the values allowed by RemindInvoiceDto (currently "whatsapp").
  Future<void> remindInvoice(String id, {required String channel});

  /// Returns the invoice quota for the current business plan.
  Future<InvoiceQuota> getQuota();
}

class InvoiceRemoteDataSourceImpl implements InvoiceRemoteDataSource {
  const InvoiceRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  @override
  Future<List<InvoiceListItemModel>> getInvoices({String? status, int? limit}) async {
    final dynamic data = limit != null
        ? await _client.get('/invoices', query: {'status': status, 'limit': '$limit'})
        : await _client.getAll('/invoices', query: {'status': status});
    final List<dynamic> list =
        unwrapList(data);
    return list
        .map((e) => InvoiceListItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<InvoiceDetailModel> getInvoice(String id) async {
    final dynamic data = await _client.get('/invoices/$id');
    return InvoiceDetailModel.fromJson(unwrapObject(data));
  }

  @override
  Future<InvoiceDetailModel> createInvoice({
    String? customerId,
    required String currency,
    required double discountAmount,
    required double vatRate,
    required List<InvoiceLineItem> items,
    String? notes,
    DateTime? dueDate,
    DateTime? issueDate,
  }) async {
    String fmtDate(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

    final dynamic data = await _client.post('/invoices', body: {
      if (customerId != null) 'customerId': customerId,
      'currency': currency,
      if (discountAmount > 0) 'discountAmount': discountAmount,
      'vatRate': vatRate,
      'issueDate': fmtDate(issueDate ?? DateTime.now()),
      if (dueDate != null) 'dueDate': fmtDate(dueDate),
      'items': items
          .map((i) => <String, dynamic>{
                'description': i.description,
                if (i.descriptionAr != null && i.descriptionAr!.isNotEmpty)
                  'descriptionAr': i.descriptionAr,
                'quantity': i.quantity,
                'unitPrice': i.unitPrice,
                if (i.productId != null) 'productId': i.productId,
                if (i.costPrice != null) 'costPrice': i.costPrice,
              })
          .toList(),
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
    return InvoiceDetailModel.fromJson(unwrapObject(data));
  }

  @override
  Future<String?> sendInvoice(String id) async {
    final dynamic data = await _client.post('/invoices/$id/send');
    return data is Map<String, dynamic> ? data['url'] as String? : null;
  }

  @override
  Future<void> voidInvoice(String id) async {
    await _client.delete('/invoices/$id');
  }

  @override
  Future<String> shareInvoice(String id) async {
    final dynamic data = await _client.post('/invoices/$id/share');
    return (data as Map<String, dynamic>)['url'] as String;
  }

  @override
  Future<List<InvoiceEvent>> getTimeline(String id) async {
    final dynamic data = await _client.get('/invoices/$id/timeline');
    return unwrapList(data)
        .map((dynamic e) {
          final Map<String, dynamic> m = e as Map<String, dynamic>;
          return InvoiceEvent(
            id: m['id'] as String? ?? '',
            type: m['type'] as String? ?? '',
            channel: m['channel'] as String?,
            createdAt: DateTime.tryParse(m['created_at'] as String? ?? '')?.toLocal() ?? DateTime.now(),
          );
        })
        .toList(growable: false);
  }

  @override
  Future<List<int>> downloadPdf(String id) => _client.getBytes('/invoices/$id/pdf');

  @override
  Future<void> recordShared(String id, String channel) async {
    await _client.post('/invoices/$id/shared', body: {'channel': channel});
  }

  @override
  Future<void> remindInvoice(String id, {required String channel}) async {
    await _client.post('/invoices/$id/remind', body: {'channel': channel});
  }

  @override
  Future<InvoiceQuota> getQuota() async {
    final dynamic data = await _client.get('/invoices/quota');
    return InvoiceQuota.fromJson(data as Map<String, dynamic>);
  }
}
