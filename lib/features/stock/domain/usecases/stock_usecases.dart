import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/stock.dart';
import '../repositories/stock_repository.dart';

class GetStockMovements {
  const GetStockMovements(this._repo);
  final StockRepository _repo;
  Future<Either<Failure, List<StockMovement>>> call({String? productId, int offset = 0}) =>
      _repo.getMovements(productId: productId, offset: offset);
}

class RecordStock {
  const RecordStock(this._repo);
  final StockRepository _repo;

  Future<Either<Failure, Unit>> received(String productId, double quantity, {String? note}) =>
      _repo.record(StockChange(productId: productId, change: quantity.abs(), reason: StockReason.purchase, note: note));

  Future<Either<Failure, Unit>> returned(String productId, double quantity, {String? note}) => _repo.record(
      StockChange(productId: productId, change: quantity.abs(), reason: StockReason.customerReturn, note: note));

  /// The person counted [counted] on the shelf; the server wants the difference.
  Future<Either<Failure, Unit>> counted(String productId,
      {required double counted, required double inStock, String? note}) async {
    // Three decimals: what the server takes.
    final double change = double.parse((counted - inStock).toStringAsFixed(3));
    if (change == 0) return right(unit);
    return _repo.record(StockChange(productId: productId, change: change, reason: StockReason.adjustment, note: note));
  }
}

class GetExpiringBatches {
  const GetExpiringBatches(this._repo);
  final StockRepository _repo;
  Future<Either<Failure, List<StockBatch>>> call() => _repo.getBatches(withinDays: 90);
}

class ReceiveBatches {
  const ReceiveBatches(this._repo);
  final StockRepository _repo;
  Future<Either<Failure, Unit>> call(List<ReceiveBatchItem> items) => _repo.receiveBatches(items);
}

class WriteOffBatch {
  const WriteOffBatch(this._repo);
  final StockRepository _repo;
  Future<Either<Failure, Unit>> call(String batchId) => _repo.writeOffBatch(batchId);
}

class GetStockPeople {
  const GetStockPeople(this._repo);
  final StockRepository _repo;
  Future<Either<Failure, Map<String, String>>> call() => _repo.getPeople();
}
