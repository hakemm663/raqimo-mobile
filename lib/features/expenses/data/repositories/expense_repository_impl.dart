import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/expense_remote_data_source.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  const ExpenseRepositoryImpl(this._remote);
  final ExpenseRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Expense>>> getExpenses({String? category}) async {
    try {
      return right(await _remote.getExpenses(category: category));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Expense>> createExpense({
    required String description,
    required double amount,
    required String currencyCode,
    required DateTime date,
    String? category,
    String? notes,
  }) async {
    try {
      return right(await _remote.createExpense(
        description: description,
        amount: amount,
        currencyCode: currencyCode,
        date: date,
        category: category,
        notes: notes,
      ));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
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
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
