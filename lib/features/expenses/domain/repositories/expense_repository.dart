import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/expense.dart';
import '../entities/receipt_draft.dart';

abstract interface class ExpenseRepository {
  Future<Either<Failure, List<Expense>>> getExpenses({String? category, int? limit});

  Future<Either<Failure, Expense>> createExpense({
    required String description,
    required double amount,
    String? currency,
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

  /// Reads a receipt photo into a draft. Saves nothing.
  Future<Either<Failure, ReceiptDraft>> scanReceipt(List<int> bytes, String contentType);

  /// Stores the receipt privately and links it to the expense.
  Future<Either<Failure, Unit>> attachReceipt(String expenseId, List<int> bytes, String contentType);

  /// A short-lived signed link to view the receipt.
  Future<Either<Failure, String>> receiptUrl(String expenseId);
}
