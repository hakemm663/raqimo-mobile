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
  final double total;

  const TopCustomer({
    required this.customerId,
    required this.name,
    required this.total,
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
