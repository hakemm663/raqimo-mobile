import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/fixed_costs.dart';
import '../repositories/fixed_costs_repository.dart';

class GetRegularCosts {
  const GetRegularCosts(this._repo);
  final FixedCostsRepository _repo;
  Future<Either<Failure, RegularCosts>> call() => _repo.getCosts();
}

class ChangeRegularCost {
  const ChangeRegularCost(this._repo);
  final FixedCostsRepository _repo;
  Future<Either<Failure, Unit>> save(RegularCostDraft draft, {String? id}) => _repo.saveCost(draft, id: id);
  Future<Either<Failure, Unit>> pause(String id, {required bool paused}) => _repo.setPaused(id, paused: paused);
  Future<Either<Failure, Unit>> delete(String id) => _repo.deleteCost(id);
}

class GetPayroll {
  const GetPayroll(this._repo);
  final FixedCostsRepository _repo;
  Future<Either<Failure, MonthPayroll>> call(DateTime month) => _repo.getPayroll(month);
}

class RecordPayroll {
  const RecordPayroll(this._repo);
  final FixedCostsRepository _repo;

  /// People without a salary are left out.
  Future<Either<Failure, Unit>> pay(DateTime month, {required DateTime paidAt, required List<PayLine> lines}) =>
      _repo.payMonth(month, paidAt: paidAt, lines: <PayLine>[
        for (final PayLine l in lines)
          if (l.gross > 0) l
      ]);
  Future<Either<Failure, Unit>> undo(DateTime month) => _repo.undoMonth(month);
}
