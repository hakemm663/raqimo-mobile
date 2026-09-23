import '../../domain/entities/dashboard_summary.dart';

/// Maps the Postgres view/RPC response (see README's `dashboard_summary`
/// SQL) onto the domain entity. Keep all snake_case <-> camelCase and
/// numeric-parsing noise contained here — nowhere else.
class DashboardSummaryModel extends DashboardSummary {
  const DashboardSummaryModel({
    required super.netProfit,
    required super.netProfitChangePct,
    required super.revenue,
    required super.revenueChangePct,
    required super.collected,
    required super.collectedChangePct,
    required super.expenses,
    required super.expensesChangePct,
    required super.outstanding,
    required super.outstandingInvoiceCount,
    required super.trend,
    super.currencyCode,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      netProfit: (json['net_profit'] as num).toDouble(),
      netProfitChangePct: (json['net_profit_change_pct'] as num?)?.toDouble() ?? 0,
      revenue: (json['revenue'] as num).toDouble(),
      revenueChangePct: (json['revenue_change_pct'] as num?)?.toDouble() ?? 0,
      collected: (json['collected'] as num).toDouble(),
      collectedChangePct: (json['collected_change_pct'] as num?)?.toDouble() ?? 0,
      expenses: (json['expenses'] as num).toDouble(),
      expensesChangePct: (json['expenses_change_pct'] as num?)?.toDouble() ?? 0,
      outstanding: (json['outstanding'] as num).toDouble(),
      outstandingInvoiceCount: (json['outstanding_invoice_count'] as num).toInt(),
      currencyCode: json['currency_code'] as String? ?? 'EGP',
      trend: ((json['trend'] as List<dynamic>?) ?? [])
          .map(
            (dynamic e) => TrendPoint(
              date: DateTime.parse(e['date'] as String),
              income: (e['income'] as num).toDouble(),
              expenses: (e['expenses'] as num).toDouble(),
            ),
          )
          .toList(growable: false),
    );
  }
}
