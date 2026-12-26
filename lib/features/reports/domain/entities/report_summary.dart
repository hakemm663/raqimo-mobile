class ReportSummary {
  final double revenue;
  final double expenses;
  final double netProfit;
  final double collectionRate;
  final double collected;
  final double outstanding;

  const ReportSummary({
    required this.revenue,
    required this.expenses,
    required this.netProfit,
    required this.collectionRate,
    required this.collected,
    required this.outstanding,
  });
}

class TrendDataPoint {
  final DateTime date;
  final double income;
  final double expense;

  const TrendDataPoint({
    required this.date,
    required this.income,
    required this.expense,
  });
}

class TopCustomer {
  final String customerId;
  final String name;

  /// Total invoiced to this customer in the period (backend column
  /// `invoiced`). Named [total] historically; it's the invoiced amount.
  final double total;

  /// Still-open balance for this customer (backend column `outstanding`).
  final double outstanding;

  const TopCustomer({
    required this.customerId,
    required this.name,
    required this.total,
    this.outstanding = 0,
  });
}

class ExpenseByCategory {
  final String category;
  final double total;

  const ExpenseByCategory({required this.category, required this.total});
}

class AgingBucket {
  final String label;
  final double total;
  final int count;

  const AgingBucket({
    required this.label,
    required this.total,
    required this.count,
  });
}

/// A customer who owes money, worst-first (GET /reports/top-debtors). Powers
/// the home "Owed to you" list of the largest late balances.
class TopDebtor {
  const TopDebtor({
    required this.customerId,
    required this.name,
    required this.outstanding,
    required this.oldestOverdueDays,
    required this.overdueCount,
  });
  final String customerId;
  final String name;
  final double outstanding;
  final int oldestOverdueDays;
  final int overdueCount;

  bool get isLate => oldestOverdueDays > 0;
}

/// Expected money-in over the next N days, from the `cashflow_forecast` RPC
/// (`GET /reports/cash-flow-forecast`). Powers the "money coming in" card.
class CashFlowForecast {
  final double expectedTotal;
  final double fromInstallments;
  final double fromOpenInvoices;
  final double overdueAmount;

  const CashFlowForecast({
    required this.expectedTotal,
    required this.fromInstallments,
    required this.fromOpenInvoices,
    required this.overdueAmount,
  });
}

/// The monthly position (income vs spend) from the `burn_rate` signal
/// (`GET /reports/burn-rate`) — last 90 days averaged to a month. Powers the
/// "monthly position" card.
class MonthlyPosition {
  final double monthlyRevenue;
  final double monthlyExpenses;
  final double monthlyNet;
  final bool burning;
  final double monthlyBurn;

  /// Estimated months of runway; null when not burning or unknown.
  final double? runwayMonths;
  final double expectedInflow90d;
  final String currencyCode;

  const MonthlyPosition({
    required this.monthlyRevenue,
    required this.monthlyExpenses,
    required this.monthlyNet,
    required this.burning,
    required this.monthlyBurn,
    required this.runwayMonths,
    required this.expectedInflow90d,
    this.currencyCode = 'EGP',
  });
}
