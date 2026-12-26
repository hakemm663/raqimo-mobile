// Payslip entity (pure Dart — no Flutter imports).
// Shape mirrors hr-people.service.ts toPayslip:
// { id, employeeId, periodMonth, gross, deductions, net, notes, paidAt, createdAt }
// All amounts are numbers as returned by the backend — never calculated in Dart.

class Payslip {
  const Payslip({
    required this.id,
    required this.employeeId,
    required this.periodMonth, // 'YYYY-MM'
    required this.gross,
    required this.deductions,
    required this.net,
    required this.createdAt,
    this.notes,
    this.paidAt,
  });
  final String id;
  final String employeeId;
  final String periodMonth;
  final num gross;
  final num deductions;
  final num net;
  final String? notes;
  final DateTime? paidAt;
  final DateTime createdAt;

  bool get isPaid => paidAt != null;
}
