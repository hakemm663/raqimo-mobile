import 'entities/report_summary.dart';

/// What the figures of a period say, as findings. Home shows the amounts; this explains them.
sealed class ReviewFinding {
  const ReviewFinding();
}

/// Money received against the same number of days before.
final class ReceivedChanged extends ReviewFinding {
  const ReceivedChanged({required this.now, required this.before});
  final double now;
  final double before;
  int get percent => _change(now, before);
}

final class CostsChanged extends ReviewFinding {
  const CostsChanged({required this.now, required this.before});
  final double now;
  final double before;
  int get percent => _change(now, before);
}

final class BiggestCost extends ReviewFinding {
  const BiggestCost({required this.category, required this.amount, required this.percent});
  final String category;
  final double amount;
  final int percent;
}

final class BillsPaid extends ReviewFinding {
  const BillsPaid({required this.percent, required this.stillOwed});
  final int percent;
  final double stillOwed;
  bool get isGood => percent >= 80;
}

class BusinessReview {
  const BusinessReview({required this.received, required this.keptPercent, required this.findings});
  final double received;

  /// Of every 100 received, how much is left after costs. Negative when more was spent.
  /// Null when nothing was received.
  final int? keptPercent;
  final List<ReviewFinding> findings;
}

/// Lists that failed to load are null: their finding is left out, never guessed.
BusinessReview reviewBusiness({
  required ReportSummary now,
  ReportSummary? before,
  List<ExpenseByCategory>? costs,
}) {
  ExpenseByCategory? cost;
  for (final ExpenseByCategory c in costs ?? const <ExpenseByCategory>[]) {
    if (c.category.trim().isNotEmpty && c.total > (cost?.total ?? 0)) cost = c;
  }
  return BusinessReview(
    received: now.collected,
    keptPercent: now.collected <= 0 ? null : (now.netProfit / now.collected * 100).round(),
    findings: <ReviewFinding>[
      if (before != null && before.collected > 0) ReceivedChanged(now: now.collected, before: before.collected),
      if (before != null && before.expenses > 0) CostsChanged(now: now.expenses, before: before.expenses),
      if (cost != null && now.expenses > 0)
        BiggestCost(
            category: cost.category,
            amount: cost.total,
            percent: (cost.total / now.expenses * 100).round().clamp(0, 100)),
      if (now.revenue > 0) BillsPaid(percent: now.collectionRate.round().clamp(0, 100), stillOwed: now.outstanding),
    ],
  );
}

int _change(double now, double before) => ((now - before) / before * 100).round();
