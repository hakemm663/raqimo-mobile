import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import 'purchasing.dart';

abstract interface class PurchasingRepository {
  Future<Either<Failure, List<BuySuggestion>>> suggestions();
  Future<Either<Failure, List<PurchaseOrder>>> orders();
  Future<Either<Failure, PurchaseOrder>> order(String id);
  Future<Either<Failure, PurchaseOrder>> create(PurchaseDraft draft);
  Future<Either<Failure, PurchaseOrder>> setStatus(String id, PurchaseStatus status);

  /// [key] names this delivery: the server counts it once, however often it is sent.
  Future<Either<Failure, Received>> receive(String id, String key, List<ReceiveLine> lines);

  Future<Either<Failure, List<Supplier>>> suppliers();
  Future<Either<Failure, Supplier>> supplier(String id);
  Future<Either<Failure, Supplier>> saveSupplier(SupplierDraft draft, {String? id});
  Future<Either<Failure, Unit>> setProduct(String supplierId, SupplierProduct product);
}
