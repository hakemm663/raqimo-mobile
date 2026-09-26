import '../../domain/entities/home_change.dart';

/// Parses the period-over-period change percentages (and currency) from the
/// backend `GET /reports/home-dashboard` response. Only the change fields and
/// currency are read here — the KPI AMOUNTS are derived from the invoice /
/// expense lists to match the website exactly (see `GetHomeSummary`).
///
/// A missing/null pct stays null (the chip is then hidden, like the web);
/// a present numeric value — including 0 — is kept.
class HomeChangeModel extends HomeChange {
  const HomeChangeModel({
    super.netProfitPct,
    super.revenuePct,
    super.collectedPct,
    super.expensesPct,
    super.currencyCode,
  });

  factory HomeChangeModel.fromJson(Map<String, dynamic> json) {
    double? pct(String key) => (json[key] as num?)?.toDouble();
    return HomeChangeModel(
      netProfitPct: pct('net_profit_change_pct'),
      revenuePct: pct('revenue_change_pct'),
      collectedPct: pct('collected_change_pct'),
      expensesPct: pct('expenses_change_pct'),
      currencyCode: json['currency_code'] as String? ?? 'EGP',
    );
  }
}
