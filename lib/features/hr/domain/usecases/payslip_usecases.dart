import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/payslip.dart';
import '../repositories/payslip_repository.dart';

/// [employeeId] must come from /hr/employees/me (resolved before calling this).
class GetMyPayslips implements UseCase<List<Payslip>, String> {
  const GetMyPayslips(this._r);
  final PayslipRepository _r;
  @override
  Future<Either<Failure, List<Payslip>>> call(String employeeId) =>
      _r.myPayslips(employeeId);
}
