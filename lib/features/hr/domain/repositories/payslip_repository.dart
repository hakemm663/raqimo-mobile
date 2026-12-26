import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/payslip.dart';

abstract interface class PayslipRepository {
  /// Employee ID is resolved from /hr/employees/me by the caller.
  Future<Either<Failure, List<Payslip>>> myPayslips(String employeeId);
}
