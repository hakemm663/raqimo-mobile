import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/expense.dart';

abstract interface class ExpenseRepository {
  Future<Either<Failure, List<Expense>>> getExpenses({String? category});
  Future<Either<Failure, Expense>> createExpense({
    required String description,
    required double amount,
    required String currencyCode,
    required DateTime date,
    String? category,
    String? notes,
  });
  Future<Either<Failure, Unit>> deleteExpense(String id);
}
