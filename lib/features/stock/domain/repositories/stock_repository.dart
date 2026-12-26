import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/stock.dart';

abstract interface class StockRepository {
  /// Newest first.
  Future<Either<Failure, List<StockMovement>>> getMovements({String? productId, int offset = 0});
  Future<Either<Failure, Unit>> record(StockChange change);

  /// Batches that expired or expire within [withinDays], earliest first.
  Future<Either<Failure, List<StockBatch>>> getBatches({required int withinDays});
  Future<Either<Failure, Unit>> receiveBatches(List<ReceiveBatchItem> items);
  Future<Either<Failure, Unit>> writeOffBatch(String batchId);

  /// Names by user id.
  Future<Either<Failure, Map<String, String>>> getPeople();
}
