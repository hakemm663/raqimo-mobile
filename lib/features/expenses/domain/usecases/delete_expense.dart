import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/expense_repository.dart';

class DeleteExpense implements UseCase<Unit, String> {
  const DeleteExpense(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String id) =>
      _repository.deleteExpense(id);
}
