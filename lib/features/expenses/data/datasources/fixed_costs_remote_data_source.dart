import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/fixed_costs.dart';
import '../models/fixed_costs_models.dart';

class FixedCostsRemoteDataSource {
  const FixedCostsRemoteDataSource(this._client);
  final BackendApiClient _client;

  static String _day(DateTime d) => '${_month(d)}-${d.day.toString().padLeft(2, '0')}';
  static String _month(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

  Future<RegularCosts> getCosts() async => regularCostsFromJson(unwrapObject(await _client.get('/recurring-expenses')));

  Future<void> saveCost(RegularCostDraft d, {String? id}) async {
    final Map<String, dynamic> body = <String, dynamic>{
      'name': d.name,
      'category': d.category,
      'amount': d.amount,
      'remindDays': d.remindDays,
      if (d.frequency != null) 'frequency': d.frequency!.name,
      if (d.start != null) 'startDate': _day(d.start!),
    };
    await (id == null
        ? _client.post('/recurring-expenses', body: body)
        : _client.patch('/recurring-expenses/$id', body: body));
  }

  Future<void> setPaused(String id, {required bool paused}) =>
      _client.patch('/recurring-expenses/$id', body: <String, dynamic>{'status': paused ? 'paused' : 'active'});

  Future<void> deleteCost(String id) => _client.delete('/recurring-expenses/$id');

  Future<MonthPayroll> getPayroll(DateTime month) async => MonthPayroll(<PayrollLine>[
        for (final dynamic r
            in unwrapList(await _client.get('/hr/payroll/summary', query: <String, String?>{'month': _month(month)})))
          payrollLineFromJson((r as Map<dynamic, dynamic>).cast<String, dynamic>()),
      ]);

  Future<void> payMonth(DateTime month, {required DateTime paidAt, required List<PayLine> lines}) =>
      _client.post('/hr/payroll/pay', body: <String, dynamic>{
        'month': _month(month),
        'paidAt': _day(paidAt),
        'lines': <Map<String, dynamic>>[
          for (final PayLine l in lines)
            <String, dynamic>{'employeeId': l.employeeId, 'gross': l.gross, 'deductions': l.deductions},
        ],
      });

  Future<void> undoMonth(DateTime month) => _client.delete('/hr/payroll/${_month(month)}');
}
