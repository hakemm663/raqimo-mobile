import 'package:fpdart/fpdart.dart';
import '../../../core/api/backend_api_client.dart';
import '../../../core/error/api_failure.dart';
import '../../../core/error/failures.dart';
import '../../workspace/domain/entities/workspace_entities.dart';
import '../domain/entities/employee.dart';
import '../domain/repositories/employee_repository.dart';
import 'employee_remote_data_source.dart';

class EmployeeRepositoryImpl implements EmployeeRepository {
  const EmployeeRepositoryImpl(this._remote);
  final EmployeeRemoteDataSource _remote;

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
  Future<Either<Failure, Employee>> employee(String id) => _guard(() => _remote.employee(id));
  @override
  Future<Either<Failure, Employee>> update(String id, EmployeeFields fields) =>
      _guard(() => _remote.update(id, fields));
  @override
  Future<Either<Failure, Employee>> archive(String id) => _guard(() => _remote.archive(id));
  @override
  Future<Either<Failure, Employee>> restore(String id) => _guard(() => _remote.restore(id));
  @override
  Future<Either<Failure, List<EmployeeDay>>> attendance(String userId, DateTime from, DateTime to) =>
      _guard(() => _remote.attendance(userId, from, to));
  @override
  Future<Either<Failure, List<HrDocument>>> documents(String id) => _guard(() => _remote.documents(id));
  @override
  Future<Either<Failure, List<HrGoal>>> goals(String employeeId) => _guard(() => _remote.goals(employeeId));
  @override
  Future<Either<Failure, List<WorkTask>>> tasks(String userId) => _guard(() => _remote.tasks(userId));
}
