import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../domain/usecases/get_expenses.dart';
import 'expenses_state.dart';

class ExpensesCubit extends Cubit<ExpensesState> {
  ExpensesCubit(this._getExpenses) : super(const ExpensesLoading());
  final GetExpenses _getExpenses;

  Future<void> load({String? category}) async {
    emit(const ExpensesLoading());
    final result = await _getExpenses(GetExpensesParams(category: category));
    result.fold(
      (f) => emit(ExpensesError(mapFailureToMessage(f, fallback: 'Could not load expenses.'))),
      (expenses) => emit(ExpensesLoaded(expenses)),
    );
  }
}
