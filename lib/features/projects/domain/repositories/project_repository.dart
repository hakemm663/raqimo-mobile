import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/project_entities.dart';

abstract interface class ProjectRepository {
  Future<Either<Failure, List<WorkProject>>> projects({String? status});
  Future<Either<Failure, WorkProjectDetail>> projectDetail(String id);
  Future<Either<Failure, List<CalendarEntry>>> calendar({
    required DateTime from,
    required DateTime to,
    bool mine = false,
  });
}
