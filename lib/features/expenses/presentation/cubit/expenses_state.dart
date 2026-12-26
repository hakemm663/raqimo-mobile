import '../../../../core/error/failures.dart';
import '../../domain/entities/expense.dart';

sealed class ExpensesState {
  const ExpensesState();
}

class ExpensesLoading extends ExpensesState {
  const ExpensesLoading();
}

class ExpensesFailed extends ExpensesState {
  const ExpensesFailed(this.failure);
  final Failure failure;
}

class ExpensesLoaded extends ExpensesState {
  const ExpensesLoaded(this.expenses, {this.canWrite = false, this.isManager = false, this.query = '', this.category});

  /// Newest first.
  final List<Expense> expenses;
  final bool canWrite;

  /// Salaries are shown to managers only.
  final bool isManager;
  final String query;

  /// Null shows every category.
  final String? category;

  bool get isFiltered => query.trim().isNotEmpty || category != null;

  /// The most used first.
  List<String> get categories {
    final Map<String, int> uses = <String, int>{};
    for (final Expense e in expenses) {
      if (e.category case final String c) uses[c] = (uses[c] ?? 0) + 1;
    }
    return uses.keys.toList()..sort((String a, String b) => uses[b]!.compareTo(uses[a]!));
  }

  List<Expense> get shown {
    final String q = query.trim().toLowerCase();
    return <Expense>[
      for (final Expense e in expenses)
        if ((category == null || e.category == category) &&
            (q.isEmpty || e.description.toLowerCase().contains(q) || (e.category ?? '').toLowerCase().contains(q)))
          e,
    ];
  }

  double totalOf(DateTime month) => expenses
      .where((Expense e) => e.spentAt.year == month.year && e.spentAt.month == month.month)
      .fold(0, (double sum, Expense e) => sum + e.amount);

  ExpensesLoaded filtered({required String query, required String? category}) =>
      ExpensesLoaded(expenses, canWrite: canWrite, isManager: isManager, query: query, category: category);
}
