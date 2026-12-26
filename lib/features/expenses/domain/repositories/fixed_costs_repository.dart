import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/fixed_costs.dart';

abstract interface class FixedCostsRepository {
  Future<Either<Failure, RegularCosts>> getCosts();

  /// Adds a cost, or changes the one with [id].
  Future<Either<Failure, Unit>> saveCost(RegularCostDraft draft, {String? id});
  Future<Either<Failure, Unit>> setPaused(String id, {required bool paused});
  Future<Either<Failure, Unit>> deleteCost(String id);

  Future<Either<Failure, MonthPayroll>> getPayroll(DateTime month);

  /// Notes that these people were paid. No money moves.
  Future<Either<Failure, Unit>> payMonth(DateTime month, {required DateTime paidAt, required List<PayLine> lines});
  Future<Either<Failure, Unit>> undoMonth(DateTime month);
}
