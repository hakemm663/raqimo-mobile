import '../../../../core/api/backend_api_client.dart';
import '../../../../core/api/api_response.dart';
import '../models/payment_model.dart';

abstract interface class PaymentRemoteDataSource {
  Future<List<PaymentModel>> getPayments({String? invoiceId});
  Future<PaymentModel> recordPayment({
    String? invoiceId,
    required double amount,
    required String currency,
    String? method,
    String? reference,
    DateTime? paidAt,
  });
  Future<void> deletePayment(String id);
}

class PaymentRemoteDataSourceImpl implements PaymentRemoteDataSource {
  const PaymentRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  @override
  Future<List<PaymentModel>> getPayments({String? invoiceId}) async {
    final dynamic data = await _client.get(
      '/payments',
      query: {'invoiceId': invoiceId},
    );
    final List<dynamic> list =
        unwrapList(data);
    return list
        .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<PaymentModel> recordPayment({
    String? invoiceId,
    required double amount,
    required String currency,
    String? method,
    String? reference,
    DateTime? paidAt,
  }) async {
    final dynamic data = await _client.post('/payments', body: {
      if (invoiceId != null) 'invoiceId': invoiceId,
      'amount': amount,
      'currency': currency,
      if (method != null) 'method': method,
      if (reference != null && reference.isNotEmpty) 'reference': reference,
      if (paidAt != null) 'paidAt': _fmtDate(paidAt),
    });
    return PaymentModel.fromJson(unwrapObject(data));
  }

  @override
  Future<void> deletePayment(String id) async {
    await _client.delete('/payments/$id');
  }

  static String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
