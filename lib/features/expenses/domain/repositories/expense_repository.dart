import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/expense.dart';

abstract interface class ExpenseRepository {
  Future<Either<Failure, List<Expense>>> getExpenses({String? category, int? limit});

  Future<Either<Failure, Expense>> createExpense({
    required String description,
    required double amount,
    required String currency,
    required DateTime spentAt,
    String? category,
    String? receiptUrl,
  });

  Future<Either<Failure, Expense>> updateExpense({
    required String id,
    String? description,
    double? amount,
    DateTime? spentAt,
    String? category,
    String? receiptUrl,
  });

  Future<Either<Failure, Unit>> deleteExpense(String id);
}
