import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/pos_sale.dart';
import '../entities/pos_shift.dart';
import '../entities/cart.dart';
import '../entities/cashier_review.dart';
import '../entities/sale_receipt.dart';
import '../repositories/held_sales_store.dart';
import '../repositories/pos_repository.dart';

class GetCurrentShift {
  const GetCurrentShift(this._repo);
  final PosRepository _repo;
  Future<Either<Failure, PosShift?>> call() => _repo.getCurrentShift();
}

class OpenShift {
  const OpenShift(this._repo);
  final PosRepository _repo;
  Future<Either<Failure, PosShift>> call(double openingCash) =>
      _repo.openShift(openingCash);
}

class CloseShift {
  const CloseShift(this._repo);
  final PosRepository _repo;
  Future<Either<Failure, PosShift>> call(double countedCash, {String? notes}) =>
      _repo.closeShift(countedCash, notes: notes);
}

/// Step 1: creates the order and returns its id. Do NOT auto-retry on timeout.
class CreatePosOrder {
  const CreatePosOrder(this._repo);
  final PosRepository _repo;
  Future<Either<Failure, String>> call(PosSaleParams params) =>
      _repo.createPosOrder(params);
}

/// Step 2: checkout for a specific orderId.
/// Repository handles HTTP 409 (order_already_invoiced) as success.
class CheckoutPosOrder {
  const CheckoutPosOrder(this._repo);
  final PosRepository _repo;
  Future<Either<Failure, PosSale>> call(String orderId, PosSaleParams params) =>
      _repo.checkoutPosOrder(orderId, params);
}

class LookupReturn {
  const LookupReturn(this._repo);
  final PosRepository _repo;
  Future<Either<Failure, ReturnLookup?>> call(String code) =>
      _repo.lookupReturn(code);
}

class RecordReturn {
  const RecordReturn(this._repo);
  final PosRepository _repo;
  Future<Either<Failure, PosReturn>> call(PosReturnParams params) =>
      _repo.recordReturn(params);
}

class RecordExchange {
  const RecordExchange(this._repo);
  final PosRepository _repo;
  Future<Either<Failure, PosExchange>> call(PosExchangeParams params) =>
      _repo.recordExchange(params);
}

class GetPosReceipt {
  const GetPosReceipt(this._repo);
  final PosRepository _repo;
  Future<Either<Failure, SaleReceipt>> call(String orderId) =>
      _repo.getReceipt(orderId);
}

class ReadHeldSales {
  const ReadHeldSales(this._store);
  final HeldSalesStore _store;
  Future<List<HeldSale>> call() => _store.read();
}

class SaveHeldSales {
  const SaveHeldSales(this._store);
  final HeldSalesStore _store;
  Future<void> call(List<HeldSale> sales) => _store.write(sales);
}

/// What the cashiers sold since [from], for the person who manages them.
class GetCashierReview {
  const GetCashierReview(this._repo);
  final PosRepository _repo;
  Future<Either<Failure, CashierReview>> call(DateTime from) => _repo.getReview(from);
}
