import 'report_summary.dart' show ExpenseByCategory;

/// A short bilingual string the backend wrote for the owner. The view picks
/// the side for the active locale; the client never composes this text.
class LocalizedText {
  const LocalizedText(this.en, this.ar);
  final String en;
  final String ar;

  /// [languageCode] is the app's active code ('en' | 'ar').
  String forLanguage(String languageCode) =>
      languageCode.toLowerCase().startsWith('ar') ? ar : en;
}

/// One ranked "what to do next" item from GET /reports/decisions. All money
/// and phrasing come straight from the backend (source of truth); the client
/// only renders and routes [toSection]/[toId].
class Decision {
  const Decision({
    required this.code,
    required this.severity,
    required this.amount,
    required this.amountMeans,
    required this.title,
    required this.why,
    required this.action,
    required this.toSection,
    this.toId,
  });

  /// Stable code, e.g. `collect_overdue` | `spent_more` | `cash_gap` |
  /// `restock_seller`. Branch on this, never on the title text.
  final String code;

  /// `high` | `medium` | `low` (high first).
  final String severity;

  /// Money at stake, in the business currency. What it means is in
  /// [amountMeans] (e.g. "you can collect").
  final double amount;
  final LocalizedText amountMeans;
  final LocalizedText title;
  final LocalizedText why;
  final LocalizedText action;

  /// Where the one action button routes.
  final String toSection;
  final String? toId;

  bool get isUrgent => severity == 'high';
}

/// A product line with profit, from the decisions payload.
/// The page of this app where the action is done. Null for a section it does not know.
String? decisionRoute(Decision d) => switch (d.toSection) {
      'invoices' => '/invoices',
      'new-invoice' => '/invoices/new',
      'expenses' => '/expenses',
      'products' || 'ops-inventory' => d.toId == null ? '/products' : '/products/${d.toId}',
      'crm-leads' => '/leads',
      'crm-companies' => '/companies',
      _ => null,
    };

class DecisionProduct {
  const DecisionProduct({
    required this.name,
    required this.revenue,
    this.profit,
    this.marginPct,
    this.id,
    this.stock,
  });

  /// Backend product ID, used to open the product detail page once it exists.
  /// Null until the products agent ships the detail route.
  final String? id;
  final String name;
  final double revenue;

  /// Null when no cost is recorded: a profit is never guessed.
  final double? profit;
  final double? marginPct;

  /// Units left (null when the business doesn't track stock for it).
  final num? stock;
}

/// The 90-day cash view: money open invoices should bring vs. three months of
/// typical cost. Null when there's no spend history to project from.
class Next90 {
  const Next90({required this.expected, required this.costs});
  final double expected;
  final double costs;
}

/// Full GET /reports/decisions payload.
class DecisionsReport {
  const DecisionsReport({
    required this.currency,
    required this.decisions,
    required this.products,
    required this.previousCosts,
    this.next90,
  });
  final String currency;
  final List<Decision> decisions;
  final List<DecisionProduct> products;

  /// Previous-period costs for comparison (empty for `period=all`).
  final List<ExpenseByCategory> previousCosts;
  final Next90? next90;

  bool get hasDecisions => decisions.isNotEmpty;
}

/// One month of the GET /reports/cash-flow table (money in vs money out, with
/// a running balance). Every figure comes from Postgres.
class CashFlowPoint {
  const CashFlowPoint({
    required this.month,
    required this.moneyIn,
    required this.moneyOut,
    required this.runningBalance,
  });
  final DateTime month;
  final double moneyIn;
  final double moneyOut;
  final double runningBalance;

  double get left => moneyIn - moneyOut;
}
