import 'package:fpdart/fpdart.dart';

import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/fixed_costs.dart';
import '../../domain/repositories/fixed_costs_repository.dart';
import '../datasources/fixed_costs_remote_data_source.dart';

class FixedCostsRepositoryImpl implements FixedCostsRepository {
  const FixedCostsRepositoryImpl(this._remote);
  final FixedCostsRemoteDataSource _remote;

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
  Future<Either<Failure, RegularCosts>> getCosts() => _try(_remote.getCosts);
  @override
  Future<Either<Failure, Unit>> saveCost(RegularCostDraft draft, {String? id}) =>
      _do(() => _remote.saveCost(draft, id: id));
  @override
  Future<Either<Failure, Unit>> setPaused(String id, {required bool paused}) =>
      _do(() => _remote.setPaused(id, paused: paused));
  @override
  Future<Either<Failure, Unit>> deleteCost(String id) => _do(() => _remote.deleteCost(id));
  @override
  Future<Either<Failure, MonthPayroll>> getPayroll(DateTime month) => _try(() => _remote.getPayroll(month));
  @override
  Future<Either<Failure, Unit>> payMonth(DateTime month, {required DateTime paidAt, required List<PayLine> lines}) =>
      _do(() => _remote.payMonth(month, paidAt: paidAt, lines: lines));
  @override
  Future<Either<Failure, Unit>> undoMonth(DateTime month) => _do(() => _remote.undoMonth(month));
}
