import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/budget.dart';

/// /expense-budgets (expense-budgets.controller.ts; numbers from the database's
/// own expense_budget_status()).
class BudgetRemoteDataSource {
  const BudgetRemoteDataSource(this._c);
  final BackendApiClient _c;

  Future<MonthBudgets> month(DateTime m) async => monthBudgetsFromJson(await _c.get('/expense-budgets',
      query: <String, String?>{'month': '${m.year}-${m.month.toString().padLeft(2, '0')}-01'}) as Map<String, dynamic>);

  Future<void> save(BudgetDraft d, {String? id}) async {
    final Map<String, dynamic> body = <String, dynamic>{
      'amount': d.amount,
      'alertPct': d.alertPercent,
      'active': d.active,
    };
    id == null
        ? await _c.post('/expense-budgets', body: <String, dynamic>{'category': d.category, ...body})
        : await _c.patch('/expense-budgets/$id', body: body);
  }

  Future<void> remove(String id) async => _c.delete('/expense-budgets/$id');
}

double _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;

MonthBudgets monthBudgetsFromJson(Map<String, dynamic> j) => MonthBudgets(
      month: DateTime.parse(j['month'] as String),
      currency: j['currency'] as String? ?? 'EGP',
      budgets: <Budget>[
        for (final dynamic b in j['budgets'] as List<dynamic>? ?? const <dynamic>[])
          _budget((b as Map<dynamic, dynamic>).cast<String, dynamic>()),
      ],
      unbudgeted: <({String category, double spent})>[
        for (final dynamic u in j['unbudgeted'] as List<dynamic>? ?? const <dynamic>[])
          (category: (u as Map<dynamic, dynamic>)['category'] as String? ?? '', spent: _d(u['spent'])),
      ],
    );

Budget _budget(Map<String, dynamic> j) => Budget(
      id: j['id'] as String,
      category: j['category'] as String?,
      amount: _d(j['amount']),
      spent: _d(j['spent']),
      remaining: _d(j['remaining']),
      forecast: _d(j['forecast']),
      status: BudgetStatus.of(j['status'] as String?),
      alertPercent: _d(j['alertPct']).round(),
      active: j['active'] as bool? ?? true,
    );
