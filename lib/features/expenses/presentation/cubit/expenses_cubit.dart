import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../domain/usecases/delete_expense.dart';
import '../../domain/usecases/get_expenses.dart';
import 'expenses_state.dart';

class ExpensesCubit extends Cubit<ExpensesState> {
  ExpensesCubit(this._getExpenses, this._deleteExpense)
      : super(const ExpensesLoading());
  final GetExpenses _getExpenses;
  final DeleteExpense _deleteExpense;

  Future<void> load({String? category}) async {
    emit(const ExpensesLoading());
    final result = await _getExpenses(GetExpensesParams(category: category));
    result.fold(
      (f) => emit(ExpensesError(mapFailureToMessage(f, fallback: 'Could not load expenses.'))),
      (expenses) => emit(ExpensesLoaded(expenses)),
    );
  }

  /// Deletes an expense then reloads. Returns null on success or a message.
  Future<String?> delete(String id) async {
    final result = await _deleteExpense(id);
    return result.fold(
      (f) => mapFailureToMessage(f, fallback: 'Could not delete the expense.'),
      (_) {
        load();
        return null;
      },
    );
  }
}
