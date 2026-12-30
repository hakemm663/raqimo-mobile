import 'expense.dart';

/// What the server says about a budget this month.
enum BudgetStatus {
  ok,
  onTrackToExceed,
  warning,
  exceeded;

  static BudgetStatus of(String? wire) => switch (wire) {
        'exceeded' => exceeded,
        'warning' => warning,
        'on_track_to_exceed' => onTrackToExceed,
        _ => ok,
      };
}

/// A monthly limit for one category, or for all spending when [category] is null.
class Budget {
  const Budget({
    required this.id,
    required this.amount,
    required this.spent,
    required this.remaining,
    required this.forecast,
    required this.status,
    this.category,
    this.alertPercent = 80,
    this.active = true,
  });

  final String id;
  final String? category;
  final double amount;
  final double spent;

  /// Below zero once more was spent than planned.
  final double remaining;

  /// Where the month ends at the pace so far.
  final double forecast;
  final BudgetStatus status;

  /// Raqimo warns when this share of the budget is used.
  final int alertPercent;
  final bool active;
}

class MonthBudgets {
  const MonthBudgets({
    required this.month,
    required this.currency,
    this.budgets = const <Budget>[],
    this.unbudgeted = const <({String category, double spent})>[],
  });

  final DateTime month;
  final String currency;
  final List<Budget> budgets;

  /// Spending in categories that have no budget of their own.
  final List<({String category, double spent})> unbudgeted;
}

typedef BudgetDraft = ({String? category, double amount, int alertPercent, bool active});

enum BudgetLeftLevel { fine, near, over }

/// One budget as it will be once the expense on the screen is saved.
typedef BudgetLeft = ({Budget budget, double left, BudgetLeftLevel level});

/// The budgets an expense of [amount] in [category] counts toward, with what stays
/// after it. Only this month's budgets and the business currency count, as on the
/// server. [editing] is already in the numbers, so its old amount is given back.
List<BudgetLeft> budgetsAfter(MonthBudgets month,
    {required String? category, required double amount, Expense? editing}) {
  String key(String? c) => (c ?? '').trim().toLowerCase();
  final bool counted = editing != null &&
      editing.currency == month.currency &&
      editing.spentAt.year == month.month.year &&
      editing.spentAt.month == month.month.month;
  return <BudgetLeft>[
    for (final Budget b in month.budgets)
      if (b.active && (b.category == null || (category != null && key(b.category) == key(category))))
        () {
          final bool had = counted && (b.category == null || key(b.category) == key(editing.category));
          final double left = b.remaining + (had ? editing.amount : 0) - amount;
          final double used = b.amount - left;
          return (
            budget: b,
            left: left,
            level: left < 0
                ? BudgetLeftLevel.over
                : used >= b.amount * b.alertPercent / 100
                    ? BudgetLeftLevel.near
                    : BudgetLeftLevel.fine,
          );
        }(),
  ];
}
