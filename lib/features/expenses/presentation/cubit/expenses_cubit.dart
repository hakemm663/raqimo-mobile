import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/domain/usecases/workspace_usecases.dart';
import '../../domain/entities/expense.dart';
import '../../domain/usecases/delete_expense.dart';
import '../../domain/usecases/get_expenses.dart';
import '../../domain/usecases/receipts.dart';
import 'expenses_state.dart';

class ExpensesCubit extends Cubit<ExpensesState> {
  ExpensesCubit(this._getExpenses, this._deleteExpense, this._getReceiptUrl, this._attachReceipt, this._access)
      : super(const ExpensesLoading());
  final GetExpenses _getExpenses;
  final DeleteExpense _deleteExpense;
  final GetReceiptUrl _getReceiptUrl;
  final AttachReceipt _attachReceipt;
  final GetWorkspaceAccess _access;

  bool _isDeleting = false;

  Future<void> load({bool quiet = false}) async {
    if (!quiet) emit(const ExpensesLoading());
    final Future<Either<Failure, WorkspaceAccess>> asking = _access(const NoParams());
    final Either<Failure, List<Expense>> result = await _getExpenses(const GetExpensesParams());
    final WorkspaceAccess? access = (await asking).toNullable();
    if (isClosed) return;
    final ExpensesState before = state;
    result.fold(
      (Failure f) {
        // A quiet refresh that fails keeps the list on screen.
        if (!quiet || before is! ExpensesLoaded) emit(ExpensesFailed(f));
      },
      (List<Expense> all) => emit(ExpensesLoaded(
        <Expense>[...all]..sort((Expense a, Expense b) => b.spentAt.compareTo(a.spentAt)),
        canWrite: access?.canWrite('expenses') ?? false,
        isManager: access?.isManager ?? false,
        query: before is ExpensesLoaded ? before.query : '',
        category: before is ExpensesLoaded ? before.category : null,
      )),
    );
  }

  void search(String query) {
    if (state case final ExpensesLoaded s) emit(s.filtered(query: query, category: s.category));
  }

  void showCategory(String? category) {
    if (state case final ExpensesLoaded s) emit(s.filtered(query: s.query, category: category));
  }

  /// A five-minute link to the private receipt.
  Future<Either<Failure, String>> receiptUrl(String expenseId) => _getReceiptUrl(expenseId);

  /// Null when it worked.
  Future<Failure?> attach(String expenseId, ReceiptFile file) async {
    final Either<Failure, Unit> r = await _attachReceipt(AttachReceiptParams(expenseId: expenseId, file: file));
    if (r.isRight() && !isClosed) await load(quiet: true);
    return r.getLeft().toNullable();
  }

  /// Null when it worked. A second call while one runs does nothing.
  Future<Failure?> delete(String id) async {
    if (_isDeleting) return null;
    _isDeleting = true;
    final Either<Failure, Unit> r = await _deleteExpense(id);
    _isDeleting = false;
    if (r.isRight() && !isClosed) await load(quiet: true);
    return r.getLeft().toNullable();
  }
}
