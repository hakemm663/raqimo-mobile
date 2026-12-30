import 'package:fpdart/fpdart.dart';
import '../../../core/api/guard_api.dart';
import '../../../core/error/failures.dart';
import '../../workspace/domain/entities/workspace_entities.dart';
import '../domain/entities/employee.dart';
import '../domain/entities/hr_file.dart';
import '../domain/entities/new_review.dart';
import '../domain/repositories/employee_repository.dart';
import 'employee_remote_data_source.dart';

class EmployeeRepositoryImpl implements EmployeeRepository {
  const EmployeeRepositoryImpl(this._remote);
  final EmployeeRemoteDataSource _remote;

  @override
  Future<Either<Failure, Employee>> employee(String id) => guardApi(() => _remote.employee(id));
  @override
  Future<Either<Failure, Employee>> update(String id, EmployeeFields fields) =>
      guardApi(() => _remote.update(id, fields));
  @override
  Future<Either<Failure, Employee>> archive(String id) => guardApi(() => _remote.archive(id));
  @override
  Future<Either<Failure, Employee>> restore(String id) => guardApi(() => _remote.restore(id));
  @override
  Future<Either<Failure, List<EmployeeDay>>> attendance(String userId, DateTime from, DateTime to) =>
      guardApi(() => _remote.attendance(userId, from, to));
  @override
  Future<Either<Failure, List<HrDocument>>> documents(String id) => guardApi(() => _remote.documents(id));
  @override
  Future<Either<Failure, List<HrGoal>>> goals(String employeeId) => guardApi(() => _remote.goals(employeeId));
  @override
  Future<Either<Failure, List<WorkTask>>> tasks(String userId) => guardApi(() => _remote.tasks(userId));
  @override
  Future<Either<Failure, Unit>> addDocument(String id, NewHrDocument document) =>
      guardApiUnit(() => _remote.addDocument(id, document));
  @override
  Future<Either<Failure, List<HrReview>>> reviews(String employeeId) => guardApi(() => _remote.reviews(employeeId));
  @override
  Future<Either<Failure, Unit>> addReview(String employeeId, NewReview review) =>
      guardApiUnit(() => _remote.addReview(employeeId, review));
}
