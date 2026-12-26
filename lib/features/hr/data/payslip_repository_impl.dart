import 'package:fpdart/fpdart.dart';
import '../../../core/api/backend_api_client.dart';
import '../../../core/error/api_failure.dart';
import '../../../core/error/failures.dart';
import '../domain/entities/payslip.dart';
import '../domain/repositories/payslip_repository.dart';
import 'payslip_remote_data_source.dart';

class PayslipRepositoryImpl implements PayslipRepository {
  const PayslipRepositoryImpl(this._remote);
  final PayslipRemoteDataSource _remote;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return right(await run());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Payslip>>> myPayslips(String employeeId) =>
      _guard(() => _remote.myPayslips(employeeId));
}
