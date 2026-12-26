import '../../domain/entities/decisions_report.dart';
import '../../domain/entities/report_summary.dart';

/// Parses GET /reports/decisions. The backend shape:
/// { period, currency, decisions:[{code,severity,amount,amountMeans,title,
///   why,action,to:{section,id?}}], products:[{name,revenue,profit,marginPct,
///   stock}], next90:{expected,costs}|null, previousCosts:[{category,amount}] }
class DecisionsReportModel {
  static double _d(dynamic v) => (v as num?)?.toDouble() ?? 0;

  static LocalizedText _loc(dynamic v) {
    if (v is Map) {
      final Map<String, dynamic> m = v.cast<String, dynamic>();
      final String en = (m['en'] ?? '') as String;
      return LocalizedText(en, (m['ar'] ?? en) as String);
    }
    final String s = (v ?? '').toString();
    return LocalizedText(s, s);
  }

  static DecisionsReport fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawD = json['decisions'] as List<dynamic>? ?? const <dynamic>[];
    final List<dynamic> rawP = json['products'] as List<dynamic>? ?? const <dynamic>[];
    final List<dynamic> rawC = json['previousCosts'] as List<dynamic>? ?? const <dynamic>[];
    final dynamic n90 = json['next90'];

    return DecisionsReport(
      currency: (json['currency'] as String?) ?? 'EGP',
      decisions: rawD.map((dynamic e) {
        final Map<String, dynamic> m = (e as Map).cast<String, dynamic>();
        final Map<String, dynamic> to = (m['to'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
        return Decision(
          code: (m['code'] ?? '') as String,
          severity: (m['severity'] ?? 'low') as String,
          amount: _d(m['amount']),
          amountMeans: _loc(m['amountMeans']),
          title: _loc(m['title']),
          why: _loc(m['why']),
          action: _loc(m['action']),
          toSection: (to['section'] ?? '') as String,
          toId: to['id'] as String?,
        );
      }).toList(growable: false),
      products: rawP.map((dynamic e) {
        final Map<String, dynamic> m = (e as Map).cast<String, dynamic>();
        return DecisionProduct(
          id: m['id'] as String?,
          name: (m['name'] ?? '') as String,
          revenue: _d(m['revenue']),
          profit: (m['profit'] as num?)?.toDouble(),
          marginPct: (m['marginPct'] as num?)?.toDouble(),
          stock: m['stock'] as num?,
        );
      }).toList(growable: false),
      previousCosts: rawC.map((dynamic e) {
        final Map<String, dynamic> m = (e as Map).cast<String, dynamic>();
        return ExpenseByCategory(
          category: (m['category'] ?? 'Other') as String,
          total: _d(m['amount']),
        );
      }).toList(growable: false),
      next90: n90 is Map
          ? Next90(
              expected: _d(n90['expected']),
              costs: _d(n90['costs']),
            )
          : null,
    );
  }

  /// Parses one row of GET /reports/cash-flow:
  /// { month, money_in, money_out, running_balance }.
  static CashFlowPoint cashFlowPoint(Map<String, dynamic> m) => CashFlowPoint(
        month: DateTime.tryParse(m['month'] as String? ?? '')?.toLocal() ?? DateTime(1970),
        moneyIn: _d(m['money_in']),
        moneyOut: _d(m['money_out']),
        runningBalance: _d(m['running_balance']),
      );
}
