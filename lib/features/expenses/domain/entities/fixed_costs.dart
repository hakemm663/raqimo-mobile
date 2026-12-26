enum CostFrequency {
  weekly,
  monthly,
  quarterly,
  yearly;

  static CostFrequency of(String? v) => values.firstWhere((CostFrequency f) => f.name == v, orElse: () => monthly);
}

enum CostStatus { active, paused, ended }

/// Rent, electricity, a subscription. The server records each payment as an
/// expense on its day.
class RegularCost {
  const RegularCost({
    required this.id,
    required this.name,
    required this.category,
    required this.amount,
    required this.frequency,
    required this.start,
    required this.next,
    required this.remindDays,
    required this.status,
    required this.recorded,
  });
  final String id;
  final String name;
  final String category;
  final double amount;
  final CostFrequency frequency;
  final DateTime start;
  final DateTime next;
  final int remindDays;
  final CostStatus status;

  /// Payments already in the expenses. After the first one its dates are fixed.
  final int recorded;
}

class RegularCosts {
  const RegularCosts(this.items, this.monthlyTotal);

  /// Next due first.
  final List<RegularCost> items;

  /// What the active ones come to in an average month.
  final double monthlyTotal;
}

/// What the form sends. [frequency] and [start] only before the first payment.
class RegularCostDraft {
  const RegularCostDraft({
    required this.name,
    required this.category,
    required this.amount,
    required this.remindDays,
    this.frequency,
    this.start,
  });
  final String name;
  final String category;
  final double amount;
  final int remindDays;
  final CostFrequency? frequency;
  final DateTime? start;
}

/// One person in a month's salaries.
class PayrollLine {
  const PayrollLine(
      {required this.employeeId,
      required this.name,
      this.job,
      this.salary,
      this.gross,
      this.deductions = 0,
      this.net,
      this.paidAt});
  final String employeeId;
  final String name;
  final String? job;

  /// On file. Null when nobody typed it.
  final double? salary;
  final double? gross;
  final double deductions;
  final double? net;
  final DateTime? paidAt;

  bool get isPaid => paidAt != null;

  /// What this person gets this month, as far as it is known.
  double get amount => net ?? salary ?? 0;
}

class MonthPayroll {
  const MonthPayroll(this.people);
  final List<PayrollLine> people;

  List<PayrollLine> get paid => <PayrollLine>[
        for (final PayrollLine p in people)
          if (p.isPaid) p
      ];
  List<PayrollLine> get due => <PayrollLine>[
        for (final PayrollLine p in people)
          if (!p.isPaid) p
      ];
  double get paidTotal => _sum(paid);
  double get dueTotal => _sum(due);
  int get withoutSalary => due.where((PayrollLine p) => p.salary == null && p.gross == null).length;

  static double _sum(List<PayrollLine> l) => l.fold(0, (double s, PayrollLine p) => s + p.amount);
}

typedef PayLine = ({String employeeId, double gross, double deductions});
