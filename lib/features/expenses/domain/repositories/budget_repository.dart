import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/budget.dart';

abstract interface class BudgetRepository {
  Future<Either<Failure, MonthBudgets>> month(DateTime month);

  /// Adds one, or changes the one with [id]. A budget keeps its category.
  Future<Either<Failure, Unit>> save(BudgetDraft draft, {String? id});
  Future<Either<Failure, Unit>> remove(String id);
}
