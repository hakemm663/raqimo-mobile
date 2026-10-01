import '../../../../core/api/backend_api_client.dart';
import '../../../../core/api/api_response.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_line_item.dart';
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
  Future<Invoice> updateInvoice(String id, {String? status});
  Future<void> voidInvoice(String id);
  Future<String> shareInvoice(String id);
}

class InvoiceRemoteDataSourceImpl implements InvoiceRemoteDataSource {
  const InvoiceRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  @override
  Future<List<InvoiceListItemModel>> getInvoices({String? status, int? limit}) async {
    final dynamic data = await _client.get(
      '/invoices',
      query: {'status': status, if (limit != null) 'limit': '$limit'},
    );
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
          .map((i) => {
                'description': i.description,
                'quantity': i.quantity,
                'unitPrice': i.unitPrice,
              })
          .toList(),
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
    return InvoiceDetailModel.fromJson(unwrapObject(data));
  }

  @override
  Future<Invoice> updateInvoice(String id, {String? status}) async {
    final dynamic data = await _client.patch('/invoices/$id', body: {
      if (status != null) 'status': status,
    });
    return InvoiceDetailModel.fromJson(unwrapObject(data));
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
}
