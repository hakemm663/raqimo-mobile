import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/budget.dart';
import '../repositories/budget_repository.dart';

class GetMonthBudgets implements UseCase<MonthBudgets, DateTime> {
  const GetMonthBudgets(this._r);
  final BudgetRepository _r;
  @override
  Future<Either<Failure, MonthBudgets>> call(DateTime month) => _r.month(month);
}

class ChangeBudget {
  const ChangeBudget(this._r);
  final BudgetRepository _r;

  Future<Either<Failure, Unit>> save(BudgetDraft draft, {String? id}) async =>
      draft.amount <= 0 ? left(const ValidationFailure('amount')) : await _r.save(draft, id: id);

  Future<Either<Failure, Unit>> remove(String id) => _r.remove(id);
}
