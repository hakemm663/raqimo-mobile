import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/project_entities.dart';
import '../repositories/project_repository.dart';

class GetProjects implements UseCase<List<WorkProject>, String?> {
  const GetProjects(this._r);
  final ProjectRepository _r;
  @override
  Future<Either<Failure, List<WorkProject>>> call(String? status) =>
      _r.projects(status: status);
}

class GetProjectDetail implements UseCase<WorkProjectDetail, String> {
  const GetProjectDetail(this._r);
  final ProjectRepository _r;
  @override
  Future<Either<Failure, WorkProjectDetail>> call(String id) =>
      _r.projectDetail(id);
}

class GetWorkCalendar
    implements
        UseCase<List<CalendarEntry>,
            ({DateTime from, DateTime to, bool mine})> {
  const GetWorkCalendar(this._r);
  final ProjectRepository _r;
  @override
  Future<Either<Failure, List<CalendarEntry>>> call(
      ({DateTime from, DateTime to, bool mine}) p) {
    if (p.to.isBefore(p.from)) {
      return Future.value(left(const ValidationFailure('to')));
    }
    return _r.calendar(from: p.from, to: p.to, mine: p.mine);
  }
}
