import 'package:fpdart/fpdart.dart';

import '../../../../core/api/guard_api.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/budget_remote_data_source.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  const BudgetRepositoryImpl(this._remote);
  final BudgetRemoteDataSource _remote;

  @override
  Future<Either<Failure, MonthBudgets>> month(DateTime month) => guardApi(() => _remote.month(month));
  @override
  Future<Either<Failure, Unit>> save(BudgetDraft draft, {String? id}) =>
      guardApiUnit(() => _remote.save(draft, id: id));
  @override
  Future<Either<Failure, Unit>> remove(String id) => guardApiUnit(() => _remote.remove(id));
}
