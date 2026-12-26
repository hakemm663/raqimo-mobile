import 'package:fpdart/fpdart.dart';
import '../../../core/api/backend_api_client.dart';
import '../../../core/error/api_failure.dart';
import '../../../core/error/failures.dart';
import '../domain/entities/project_entities.dart';
import '../domain/repositories/project_repository.dart';
import 'project_remote_data_source.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  const ProjectRepositoryImpl(this._remote);
  final ProjectRemoteDataSource _remote;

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
  Future<Either<Failure, List<WorkProject>>> projects({String? status}) =>
      _guard(() => _remote.projects(status: status));

  @override
  Future<Either<Failure, WorkProjectDetail>> projectDetail(String id) =>
      _guard(() => _remote.projectDetail(id));

  @override
  Future<Either<Failure, List<CalendarEntry>>> calendar({
    required DateTime from,
    required DateTime to,
    bool mine = false,
  }) =>
      _guard(() => _remote.calendar(from: from, to: to, mine: mine));
}
