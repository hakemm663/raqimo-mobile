import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class GetExpenses implements UseCase<List<Expense>, GetExpensesParams> {
  const GetExpenses(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, List<Expense>>> call(GetExpensesParams params) =>
      _repository.getExpenses(category: params.category);
}

class GetExpensesParams {
  const GetExpensesParams({this.category});
  final String? category;
}
