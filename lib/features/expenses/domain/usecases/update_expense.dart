import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class UpdateExpense implements UseCase<Expense, UpdateExpenseParams> {
  const UpdateExpense(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, Expense>> call(UpdateExpenseParams params) =>
      _repository.updateExpense(
        id: params.id,
        description: params.description,
        amount: params.amount,
        spentAt: params.spentAt,
        category: params.category,
        receiptUrl: params.receiptUrl,
      );
}

class UpdateExpenseParams {
  const UpdateExpenseParams({
    required this.id,
    this.description,
    this.amount,
    this.spentAt,
    this.category,
    this.receiptUrl,
  });

  final String id;
  final String? description;
  final double? amount;
  final DateTime? spentAt;
  final String? category;
  final String? receiptUrl;
}
