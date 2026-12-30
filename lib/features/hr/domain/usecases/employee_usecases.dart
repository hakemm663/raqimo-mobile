import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../entities/employee.dart';
import '../entities/hr_file.dart';
import '../entities/new_review.dart';
import '../repositories/employee_repository.dart';

class GetEmployee implements UseCase<Employee, String> {
  const GetEmployee(this._r);
  final EmployeeRepository _r;
  @override
  Future<Either<Failure, Employee>> call(String id) => _r.employee(id);
}

class UpdateEmployee implements UseCase<Employee, ({String id, EmployeeFields fields})> {
  const UpdateEmployee(this._r);
  final EmployeeRepository _r;
  @override
  Future<Either<Failure, Employee>> call(({String id, EmployeeFields fields}) p) {
    if (p.fields.fullName != null && p.fields.fullName!.trim().isEmpty) {
      return Future.value(left(const ValidationFailure('fullName')));
    }
    return _r.update(p.id, p.fields);
  }
}

class ArchiveEmployee implements UseCase<Employee, String> {
  const ArchiveEmployee(this._r);
  final EmployeeRepository _r;
  @override
  Future<Either<Failure, Employee>> call(String id) => _r.archive(id);
}

class RestoreEmployee implements UseCase<Employee, String> {
  const RestoreEmployee(this._r);
  final EmployeeRepository _r;
  @override
  Future<Either<Failure, Employee>> call(String id) => _r.restore(id);
}

class GetEmployeeAttendance implements UseCase<List<EmployeeDay>, ({String userId, DateTime from, DateTime to})> {
  const GetEmployeeAttendance(this._r);
  final EmployeeRepository _r;
  @override
  Future<Either<Failure, List<EmployeeDay>>> call(({String userId, DateTime from, DateTime to}) p) =>
      _r.attendance(p.userId, p.from, p.to);
}

class GetEmployeeDocuments implements UseCase<List<HrDocument>, String> {
  const GetEmployeeDocuments(this._r);
  final EmployeeRepository _r;
  @override
  Future<Either<Failure, List<HrDocument>>> call(String id) => _r.documents(id);
}

class GetEmployeeGoals implements UseCase<List<HrGoal>, String> {
  const GetEmployeeGoals(this._r);
  final EmployeeRepository _r;
  @override
  Future<Either<Failure, List<HrGoal>>> call(String id) => _r.goals(id);
}

class GetEmployeeTasks implements UseCase<List<WorkTask>, String> {
  const GetEmployeeTasks(this._r);
  final EmployeeRepository _r;
  @override
  Future<Either<Failure, List<WorkTask>>> call(String userId) => _r.tasks(userId);
}

class AddEmployeeDocument implements UseCase<Unit, ({String employeeId, NewHrDocument document})> {
  const AddEmployeeDocument(this._r);
  final EmployeeRepository _r;
  @override
  Future<Either<Failure, Unit>> call(({String employeeId, NewHrDocument document}) p) async {
    if (p.document.title.trim().isEmpty) return left(const ValidationFailure('title'));
    if (p.document.file.tooLarge) return left(const ValidationFailure('file'));
    return _r.addDocument(p.employeeId, p.document);
  }
}

class GetEmployeeReviews implements UseCase<List<HrReview>, String> {
  const GetEmployeeReviews(this._r);
  final EmployeeRepository _r;
  @override
  Future<Either<Failure, List<HrReview>>> call(String employeeId) => _r.reviews(employeeId);
}

class AddEmployeeReview implements UseCase<Unit, ({String employeeId, NewReview review})> {
  const AddEmployeeReview(this._r);
  final EmployeeRepository _r;
  @override
  Future<Either<Failure, Unit>> call(({String employeeId, NewReview review}) p) async {
    if (p.review.period.trim().isEmpty) return left(const ValidationFailure('period'));
    if (p.review.rating < 1 || p.review.rating > 5) return left(const ValidationFailure('rating'));
    return _r.addReview(p.employeeId, p.review);
  }
}
