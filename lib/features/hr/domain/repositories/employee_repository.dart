import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../entities/employee.dart';
import '../entities/hr_file.dart';
import '../entities/new_review.dart';

abstract interface class EmployeeRepository {
  Future<Either<Failure, Employee>> employee(String id);
  Future<Either<Failure, Employee>> update(String id, EmployeeFields fields);
  Future<Either<Failure, Employee>> archive(String id);
  Future<Either<Failure, Employee>> restore(String id);
  Future<Either<Failure, List<EmployeeDay>>> attendance(String userId, DateTime from, DateTime to);
  Future<Either<Failure, List<HrDocument>>> documents(String id);
  Future<Either<Failure, Unit>> addDocument(String id, NewHrDocument document);
  Future<Either<Failure, List<HrReview>>> reviews(String employeeId);
  Future<Either<Failure, Unit>> addReview(String employeeId, NewReview review);
  Future<Either<Failure, List<HrGoal>>> goals(String employeeId);
  Future<Either<Failure, List<WorkTask>>> tasks(String userId);
}
