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
        currency: params.currency,
        spentAt: params.spentAt,
        category: params.category,
        receiptUrl: params.receiptUrl,
      );
}

class CreateExpenseParams {
  const CreateExpenseParams({
    required this.description,
    required this.amount,
    this.currency,
    required this.spentAt,
    this.category,
    this.receiptUrl,
  });

  final String description;
  final double amount;
  /// Null → the business's default currency (decided by the backend).
  final String? currency;
  final DateTime spentAt;
  final String? category;
  final String? receiptUrl;
}
