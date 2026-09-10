import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class CreateExpense implements UseCase<Expense, CreateExpenseParams> {
  const CreateExpense(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, Expense>> call(CreateExpenseParams params) =>
      _repository.createExpense(
        description: params.description,
        amount: params.amount,
        currencyCode: params.currencyCode,
        date: params.date,
        category: params.category,
        notes: params.notes,
      );
}

class CreateExpenseParams {
  const CreateExpenseParams({
    required this.description,
    required this.amount,
    required this.currencyCode,
    required this.date,
    this.category,
    this.notes,
  });

  final String description;
  final double amount;
  final String currencyCode;
  final DateTime date;
  final String? category;
  final String? notes;
}
