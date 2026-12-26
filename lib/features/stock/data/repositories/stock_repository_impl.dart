import 'package:fpdart/fpdart.dart';

import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/stock.dart';
import '../../domain/repositories/stock_repository.dart';
import '../datasources/stock_remote_data_source.dart';

class StockRepositoryImpl implements StockRepository {
  const StockRepositoryImpl(this._remote);
  final StockRemoteDataSource _remote;

  Future<Either<Failure, T>> _try<T>(Future<T> Function() call) async {
    try {
      return right(await call());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  Future<Either<Failure, Unit>> _do(Future<void> Function() call) => _try(() async {
        await call();
        return unit;
      });

  @override
  Future<Either<Failure, List<StockMovement>>> getMovements({String? productId, int offset = 0}) =>
      _try(() => _remote.getMovements(productId: productId, offset: offset));

  @override
  Future<Either<Failure, Unit>> record(StockChange change) => _do(() => _remote.addMovement(change));

  @override
  Future<Either<Failure, List<StockBatch>>> getBatches({required int withinDays}) =>
      _try(() => _remote.getBatches(withinDays: withinDays));

  @override
  Future<Either<Failure, Unit>> receiveBatches(List<ReceiveBatchItem> items) =>
      _do(() => _remote.receiveBatches(items));

  @override
  Future<Either<Failure, Unit>> writeOffBatch(String batchId) => _do(() => _remote.writeOffBatch(batchId));

  @override
  Future<Either<Failure, Map<String, String>>> getPeople() => _try(_remote.getPeople);
}
