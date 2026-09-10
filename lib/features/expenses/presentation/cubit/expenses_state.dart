import '../../domain/entities/expense.dart';

sealed class ExpensesState {
  const ExpensesState();
}

class ExpensesLoading extends ExpensesState {
  const ExpensesLoading();
}

class ExpensesLoaded extends ExpensesState {
  const ExpensesLoaded(this.expenses);
  final List<Expense> expenses;

  double get totalAmount => expenses.fold(0.0, (sum, e) => sum + e.amount);
  String get currencyCode => expenses.isNotEmpty ? expenses.first.currencyCode : 'EGP';
}

class ExpensesError extends ExpensesState {
  const ExpensesError(this.message);
  final String message;
}
