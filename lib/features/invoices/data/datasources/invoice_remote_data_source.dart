import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/invoice_line_item.dart';
import '../models/invoice_list_item_model.dart';

abstract interface class InvoiceRemoteDataSource {
  Future<List<InvoiceListItemModel>> getInvoices({String? status});
  Future<InvoiceListItemModel> createInvoice({
    String? customerId,
    required String currencyCode,
    required double discount,
    required double vatRate,
    required List<InvoiceLineItem> items,
    String? notes,
    DateTime? dueAt,
  });
  Future<void> voidInvoice(String id);
  Future<String> getShareLink(String id);
}

class InvoiceRemoteDataSourceImpl implements InvoiceRemoteDataSource {
  const InvoiceRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  @override
  Future<List<InvoiceListItemModel>> getInvoices({String? status}) async {
    final dynamic data = await _client.get(
      '/invoices',
      query: {'status': status},
    );
    final List<dynamic> list =
        data['data'] as List<dynamic>? ?? data as List<dynamic>;
    return list
        .map((e) => InvoiceListItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<InvoiceListItemModel> createInvoice({
    String? customerId,
    required String currencyCode,
    required double discount,
    required double vatRate,
    required List<InvoiceLineItem> items,
    String? notes,
    DateTime? dueAt,
  }) async {
    final dynamic data = await _client.post('/invoices', body: {
      if (customerId != null) 'customer_id': customerId,
      'currency_code': currencyCode,
      'discount': discount,
      'vat_rate': vatRate,
      'items': items
          .map((i) => {
                'description': i.description,
                'quantity': i.quantity,
                'unit_price': i.unitPrice,
              })
          .toList(),
      if (notes != null) 'notes': notes,
      if (dueAt != null) 'due_date': dueAt.toIso8601String().split('T').first,
    });
    return InvoiceListItemModel.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> voidInvoice(String id) async {
    await _client.post('/invoices/$id/void');
  }

  @override
  Future<String> getShareLink(String id) async {
    final dynamic data = await _client.get('/invoices/$id/share-link');
    return (data as Map<String, dynamic>)['url'] as String;
  }
}
