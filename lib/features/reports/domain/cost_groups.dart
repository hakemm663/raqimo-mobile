import 'entities/report_summary.dart';

class GroupedExpense {
  const GroupedExpense({
    required this.category,
    required this.amount,
    this.isOther = false,
  });
  final String category;
  final double amount;

  /// True when this row rolls up two or more tail categories.
  final bool isOther;
}

/// Takes up to [maxGroups] largest categories; the rest become a single
/// "Other" group. If the input is empty, returns empty. The list is already
/// sorted descending by amount on the server; we keep that order.
///
/// Edge cases:
/// - `total` is never computed here; each [GroupedExpense.amount] is a server
///   value and the caller divides by their own sum to avoid double-rounding.
/// - If the total of all visible rows is 0, percentages the caller computes
///   should render "—" not "0%" (rule from METRICS.md §0.5).
List<GroupedExpense> groupExpenses(
  List<ExpenseByCategory> expenses, {
  int maxGroups = 4,
  String otherLabel = 'Other',
}) {
  if (expenses.isEmpty) return const [];
  if (expenses.length <= maxGroups) {
    return expenses
        .map((ExpenseByCategory e) =>
            GroupedExpense(category: e.category, amount: e.total))
        .toList();
  }
  final List<GroupedExpense> top = expenses
      .sublist(0, maxGroups)
      .map((ExpenseByCategory e) =>
          GroupedExpense(category: e.category, amount: e.total))
      .toList();
  final double otherTotal = expenses
      .sublist(maxGroups)
      .fold(0.0, (double s, ExpenseByCategory e) => s + e.total);
  if (otherTotal > 0.5) {
    top.add(GroupedExpense(
        category: otherLabel, amount: otherTotal, isOther: true));
  }
  return top;
}

/// Safe percentage: returns null when denominator is zero or negative (render
/// as "—", not "0%"). See METRICS.md §0.5.
double? safePercent(double part, double total) {
  if (total <= 0) return null;
  return (part / total * 100).clamp(0.0, 100.0);
}
