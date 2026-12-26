import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/receipt_draft.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/expense_remote_data_source.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  const ExpenseRepositoryImpl(this._remote);
  final ExpenseRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Expense>>> getExpenses({String? category, int? limit}) async {
    try {
      return right(await _remote.getExpenses(category: category, limit: limit));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Expense>> createExpense({
    required String description,
    required double amount,
    String? currency,
    required DateTime spentAt,
    String? category,
    String? receiptUrl,
  }) async {
    try {
      return right(await _remote.createExpense(
        description: description,
        amount: amount,
        currency: currency,
        spentAt: spentAt,
        category: category,
        receiptUrl: receiptUrl,
      ));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Expense>> updateExpense({
    required String id,
    String? description,
    double? amount,
    DateTime? spentAt,
    String? category,
    String? receiptUrl,
  }) async {
    try {
      return right(await _remote.updateExpense(
        id: id,
        description: description,
        amount: amount,
        spentAt: spentAt,
        category: category,
        receiptUrl: receiptUrl,
      ));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteExpense(String id) async {
    try {
      await _remote.deleteExpense(id);
      return right(unit);
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ReceiptDraft>> scanReceipt(List<int> bytes, String contentType) =>
      _guard(() => _remote.scanReceipt(bytes, contentType));

  @override
  Future<Either<Failure, Unit>> attachReceipt(String expenseId, List<int> bytes, String contentType) =>
      _guard(() async {
        await _remote.attachReceipt(expenseId, bytes, contentType);
        return unit;
      });

  @override
  Future<Either<Failure, String>> receiptUrl(String expenseId) => _guard(() => _remote.receiptUrl(expenseId));

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return right(await run());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
