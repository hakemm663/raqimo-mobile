import '../../../core/api/backend_api_client.dart';
import '../domain/entities/payslip.dart';

/// REST calls for GET /hr/employees/{id}/payslips.
/// Path confirmed in openapi.json + hr-people.controller.ts:101 + hr-people.service.ts:324.
/// Row shape from toPayslip: { id, employeeId, periodMonth, gross, deductions, net, notes, paidAt, createdAt }
class PayslipRemoteDataSource {
  const PayslipRemoteDataSource(this._c);
  final BackendApiClient _c;

  static const String _basePath = '/hr/employees';
  static List<dynamic> _list(dynamic d) =>
      d is List ? d : ((d as Map<String, dynamic>)['data'] as List<dynamic>? ?? const <dynamic>[]);

  Payslip _payslip(Map<String, dynamic> p) => Payslip(
        id: p['id'] as String,
        employeeId: p['employeeId'] as String? ?? '',
        periodMonth: p['periodMonth'] as String? ?? '',
        gross: (p['gross'] as num?) ?? 0,
        deductions: (p['deductions'] as num?) ?? 0,
        net: (p['net'] as num?) ?? 0,
        notes: p['notes'] as String?,
        paidAt: p['paidAt'] != null
            ? DateTime.tryParse(p['paidAt'] as String)?.toLocal()
            : null,
        createdAt: DateTime.tryParse(p['createdAt'] as String? ?? '')?.toLocal() ?? DateTime.now(),
      );

  /// GET /hr/employees/{employeeId}/payslips
  Future<List<Payslip>> myPayslips(String employeeId) async => _list(
        await _c.get('$_basePath/$employeeId/payslips',
            query: const <String, String?>{'limit': '60'}),
      ).map((e) => _payslip(e as Map<String, dynamic>)).toList();
}
