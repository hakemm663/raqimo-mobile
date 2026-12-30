import 'package:fpdart/fpdart.dart';

import '../../../core/api/api_response.dart';
import '../../../core/api/backend_api_client.dart';
import '../../../core/api/guard_api.dart';
import '../../../core/error/failures.dart';
import '../domain/purchasing.dart';
import '../domain/purchasing_repository.dart';
import 'purchasing_models.dart';

class PurchasingRepositoryImpl implements PurchasingRepository {
  const PurchasingRepositoryImpl(this._api);
  final BackendApiClient _api;

  Future<Either<Failure, List<T>>> _list<T>(Future<dynamic> Function() get, T Function(Map<String, dynamic>) read) =>
      guardApi(() async => unwrapList(await get()).whereType<Map<String, dynamic>>().map(read).toList());

  @override
  Future<Either<Failure, List<BuySuggestion>>> suggestions() =>
      _list(() => _api.get('/supply/suggestions'), suggestionFromJson);
  @override
  Future<Either<Failure, List<PurchaseOrder>>> orders() =>
      _list(() => _api.get('/supply/orders', query: <String, String?>{'limit': '100'}), purchaseFromJson);
  @override
  Future<Either<Failure, List<Supplier>>> suppliers() =>
      _list(() => _api.getAll('/supply/suppliers'), supplierFromJson);

  @override
  Future<Either<Failure, PurchaseOrder>> order(String id) =>
      guardApi(() async => purchaseFromJson(unwrapObject(await _api.get('/supply/orders/$id'))));
  @override
  Future<Either<Failure, PurchaseOrder>> create(PurchaseDraft draft) => guardApi(
      () async => purchaseFromJson(unwrapObject(await _api.post('/supply/orders', body: purchaseToJson(draft)))));
  @override
  Future<Either<Failure, PurchaseOrder>> setStatus(String id, PurchaseStatus status) =>
      guardApi(() async => purchaseFromJson(
          unwrapObject(await _api.post('/supply/orders/$id/status', body: <String, dynamic>{'status': status.name}))));

  @override
  Future<Either<Failure, Received>> receive(String id, String key, List<ReceiveLine> lines) => guardApi(() async {
        final Map<String, dynamic> r = unwrapObject(await _api.post('/supply/orders/$id/receive',
            body: <String, dynamic>{'key': key, 'lines': lines.map(receiveToJson).toList()}));
        return (order: purchaseFromJson(r['order'] as Map<String, dynamic>), again: r['deduped'] == true);
      });

  @override
  Future<Either<Failure, Supplier>> supplier(String id) =>
      guardApi(() async => supplierFromJson(unwrapObject(await _api.get('/supply/suppliers/$id'))));
  @override
  Future<Either<Failure, Supplier>> saveSupplier(SupplierDraft draft, {String? id}) => guardApi(() async {
        final Map<String, dynamic> body = supplierToJson(draft, isNew: id == null);
        return supplierFromJson(unwrapObject(id == null
            ? await _api.post('/supply/suppliers', body: body)
            : await _api.patch('/supply/suppliers/$id', body: body)));
      });
  @override
  Future<Either<Failure, Unit>> setProduct(String supplierId, SupplierProduct p) =>
      guardApiUnit(() => _api.put('/supply/suppliers/$supplierId/products', body: <String, dynamic>{
            'productId': p.productId,
            'unitCost': p.unitCost,
            'leadDays': p.leadDays,
            'preferred': true,
          }));
}
