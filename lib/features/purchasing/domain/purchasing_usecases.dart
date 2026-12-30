import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../../core/utils/send_once.dart';
import 'purchasing.dart';
import 'purchasing_repository.dart';

class GetPurchasing {
  const GetPurchasing(this._repo);
  final PurchasingRepository _repo;

  Future<Either<Failure, (List<BuySuggestion>, List<PurchaseOrder>, List<Supplier>)>> call() async {
    final Future<Either<Failure, List<BuySuggestion>>> suggestions = _repo.suggestions();
    final Future<Either<Failure, List<PurchaseOrder>>> orders = _repo.orders();
    final Either<Failure, List<Supplier>> suppliers = await _repo.suppliers();
    final Either<Failure, List<BuySuggestion>> s = await suggestions;
    final Either<Failure, List<PurchaseOrder>> o = await orders;
    return s.flatMap((List<BuySuggestion> s) =>
        o.flatMap((List<PurchaseOrder> o) => suppliers.map((List<Supplier> x) => (s, o, x))));
  }
}

class GetPurchaseOrder {
  const GetPurchaseOrder(this._repo);
  final PurchasingRepository _repo;
  Future<Either<Failure, PurchaseOrder>> call(String id) => _repo.order(id);
}

class SavePurchaseOrder {
  const SavePurchaseOrder(this._repo);
  final PurchasingRepository _repo;
  Future<Either<Failure, PurchaseOrder>> call(PurchaseDraft draft) => _repo.create(draft);
}

class SetPurchaseStatus {
  const SetPurchaseStatus(this._repo);
  final PurchasingRepository _repo;
  Future<Either<Failure, PurchaseOrder>> call(String id, PurchaseStatus status) => _repo.setStatus(id, status);
}

/// Counts a delivery into stock. The key of a try that got no answer is kept
/// for its order, also when the page is closed or the numbers are changed, so
/// nothing is added twice.
class ReceivePurchase {
  ReceivePurchase(this._repo);
  final PurchasingRepository _repo;
  final Map<String, SendOnce> _keys = <String, SendOnce>{};

  Future<Either<Failure, Received>> call(String orderId, List<ReceiveLine> lines) async {
    final SendOnce once = _keys.putIfAbsent(orderId, SendOnce.new);
    // The server refuses a delivery in which one line says nothing.
    final Either<Failure, Received> r = await _repo.receive(
      orderId,
      once.keyFor(orderId),
      <ReceiveLine>[...lines.where((ReceiveLine l) => !l.isEmpty)],
    );
    once.settle(r.getLeft().toNullable());
    return r;
  }
}

class GetSupplier {
  const GetSupplier(this._repo);
  final PurchasingRepository _repo;
  Future<Either<Failure, Supplier>> call(String id) => _repo.supplier(id);
}

class SaveSupplier {
  const SaveSupplier(this._repo);
  final PurchasingRepository _repo;
  Future<Either<Failure, Supplier>> call(SupplierDraft draft, {String? id}) => _repo.saveSupplier(draft, id: id);
}

class SetSupplierProduct {
  const SetSupplierProduct(this._repo);
  final PurchasingRepository _repo;
  Future<Either<Failure, Unit>> call(String supplierId, SupplierProduct product) =>
      _repo.setProduct(supplierId, product);
}
