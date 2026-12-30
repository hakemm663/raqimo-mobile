import '../../../../core/api/backend_api_client.dart';
import '../../../../core/api/api_response.dart';
import '../../domain/repositories/pos_repository.dart';
import '../../domain/entities/cashier_review.dart';
import '../models/cashier_review_model.dart';
import '../models/pos_sale_model.dart';
import '../models/pos_shift_model.dart';

abstract interface class PosRemoteDataSource {
  /// Returns null only when the backend returns null (no open shift).
  /// Any other failure throws [BackendApiException].
  Future<PosShiftModel?> getCurrentShift();

  Future<PosShiftModel> openShift(double openingCash);
  Future<PosShiftModel> closeShift(double countedCash, {String? notes});

  /// Step 1: POST /commerce/orders with channel=pos. Returns the order id.
  Future<String> createPosOrder(PosSaleParams params, {required String clientKey});

  /// Step 2: POST /commerce/orders/{orderId}/checkout.
  /// Caller (repository) handles HTTP 409 as "already invoiced".
  Future<PosSaleModel> checkoutPosOrder(String orderId, PosSaleParams params);

  Future<ReturnLookupModel?> lookupReturn(String code);
  Future<PosReturnModel> recordReturn(PosReturnParams params);
  Future<PosExchangeModel> recordExchange(PosExchangeParams params);
  Future<Map<String, dynamic>> getReceipt(String orderId);

  /// Counter orders, payments, drawers and returns since [from], and the names
  /// of the team.
  Future<CashierReview> getReview(DateTime from);
}

class PosRemoteDataSourceImpl implements PosRemoteDataSource {
  const PosRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  /// GET /commerce/pos/shift
  /// Returns null when the backend returns null (no open shift this cashier).
  /// Does NOT catch exceptions — network/server errors must propagate so the
  /// repository can return a Failure (not silently treat "error" as "no shift").
  @override
  Future<PosShiftModel?> getCurrentShift() async {
    final dynamic data = await _client.get('/commerce/pos/shift');
    if (data == null) return null;
    final Map<String, dynamic> obj = data as Map<String, dynamic>;
    if (obj.isEmpty) return null;
    return PosShiftModel.fromJson(obj);
  }

  /// POST /commerce/pos/shift/open — OpenShiftDto: {openingCash}
  @override
  Future<PosShiftModel> openShift(double openingCash) async {
    final dynamic data = await _client.post(
      '/commerce/pos/shift/open',
      body: {'openingCash': openingCash},
    );
    return PosShiftModel.fromJson(unwrapObject(data));
  }

  /// POST /commerce/pos/shift/close — CloseShiftDto: {countedCash, notes?}
  @override
  Future<PosShiftModel> closeShift(double countedCash, {String? notes}) async {
    final dynamic data = await _client.post(
      '/commerce/pos/shift/close',
      body: {
        'countedCash': countedCash,
        if (notes != null) 'notes': notes,
      },
    );
    return PosShiftModel.fromJson(unwrapObject(data));
  }

  /// Step 1: POST /commerce/orders with channel=pos.
  /// Returns the order id; the same [clientKey] returns the same order.
  @override
  Future<String> createPosOrder(PosSaleParams params, {required String clientKey}) async {
    final dynamic data = await _client.post('/commerce/orders', body: {
      'clientKey': clientKey,
      'channel': 'pos',
      'status': 'confirmed',
      'items': params.items
          .map((i) => {
                'description': i.description,
                'quantity': i.quantity,
                'unitPrice': i.unitPrice,
                if (i.productId != null) 'productId': i.productId,
              })
          .toList(),
      if (params.customerId != null) 'customerId': params.customerId,
    });
    final Map<String, dynamic> order = unwrapObject(data);
    return order['id'] as String;
  }

  /// Step 2: POST /commerce/orders/{orderId}/checkout (OrderInvoiceDto).
  /// Returns [PosSaleModel] from {order, receipt} shape.
  @override
  Future<PosSaleModel> checkoutPosOrder(String orderId, PosSaleParams params) async {
    final Map<String, dynamic> body = {
      'mode': params.payLater ? 'sent' : 'paid_now',
      if (!params.payLater) 'paymentMethod': params.paymentMethod,
      if ((params.discount ?? 0) > 0) 'discount': params.discount,
    };
    final dynamic data = await _client.post('/commerce/orders/$orderId/checkout', body: body);
    return PosSaleModel.fromInvoiceOrder(data as Map<String, dynamic>);
  }

  /// GET /commerce/pos/returns/lookup?code=...
  @override
  Future<ReturnLookupModel?> lookupReturn(String code) async {
    final dynamic data = await _client.get('/commerce/pos/returns/lookup', query: {'code': code});
    if (data == null) return null;
    final Map<String, dynamic> obj = data as Map<String, dynamic>;
    if (obj.isEmpty) return null;
    return ReturnLookupModel.fromJson(obj);
  }

  /// POST /commerce/pos/returns — PosReturnDto
  @override
  Future<PosReturnModel> recordReturn(PosReturnParams params) async {
    final dynamic data = await _client.post('/commerce/pos/returns', body: {
      'orderId': params.orderId,
      'lines': params.lines.map((l) => {'orderItemId': l.orderItemId, 'quantity': l.quantity}).toList(),
      'method': params.method,
      if (params.reason != null) 'reason': params.reason,
    });
    return PosReturnModel.fromJson(unwrapObject(data));
  }

  /// POST /commerce/pos/exchange — PosExchangeDto
  @override
  Future<PosExchangeModel> recordExchange(PosExchangeParams params) async {
    final dynamic data = await _client.post('/commerce/pos/exchange', body: {
      'returnOrderId': params.returnOrderId,
      'lines': params.lines.map((l) => {'orderItemId': l.orderItemId, 'quantity': l.quantity}).toList(),
      'newOrderId': params.newOrderId,
      'method': params.method,
      if (params.reason != null) 'reason': params.reason,
    });
    return PosExchangeModel.fromJson(unwrapObject(data));
  }

  /// GET /commerce/orders/{id}/receipt
  @override
  Future<Map<String, dynamic>> getReceipt(String orderId) async {
    final dynamic data = await _client.get('/commerce/orders/$orderId/receipt');
    return unwrapObject(data);
  }

  @override
  Future<CashierReview> getReview(DateTime from) async {
    final String since = from.toUtc().toIso8601String();
    final List<List<dynamic>> r = await Future.wait(<Future<List<dynamic>>>[
      _client.getAll('/commerce/orders', query: <String, String?>{'channel': 'pos', 'from': since}),
      _client.getAll('/payments', query: <String, String?>{'from': since}),
      _client.getAll('/team'),
      _till(() async => await _client.get('/commerce/pos/shifts',
          query: <String, String?>{'from': from.toIso8601String().substring(0, 10)}) as List<dynamic>),
      _till(() => _client.getAll('/commerce/pos/returns', query: <String, String?>{'from': since})),
    ]);
    return cashierReviewFromJson(orders: r[0], payments: r[1], members: r[2], shifts: r[3], returns: r[4]);
  }

  /// A business that sells without a till has no drawers and no returns.
  static Future<List<dynamic>> _till(Future<List<dynamic>> Function() call) async {
    try {
      return await call();
    } on BackendApiException catch (e) {
      if (e.code == 'module_not_for_type') return const <dynamic>[];
      rethrow;
    }
  }
}
