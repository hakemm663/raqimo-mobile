import 'package:fpdart/fpdart.dart';
import '../../../core/api/backend_api_client.dart';
import '../../../core/error/api_failure.dart';
import '../../../core/error/failures.dart';
import '../../workspace/domain/entities/workspace_entities.dart' show WorkTask;
import '../domain/entities/task.dart';
import '../domain/repositories/work_task_repository.dart';
import 'work_task_remote_data_source.dart';

class WorkTaskRepositoryImpl implements WorkTaskRepository {
  const WorkTaskRepositoryImpl(this._remote);
  final WorkTaskRemoteDataSource _remote;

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
  Future<Either<Failure, List<WorkTask>>> tasks({required bool mine}) =>
      _guard(() => _remote.tasks(mine: mine));

  @override
  Future<Either<Failure, List<TaskProject>>> projects() => _guard(_remote.projects);

  @override
  Future<Either<Failure, Workload>> workload() => _guard(_remote.workload);

  @override
  Future<Either<Failure, TaskDetail>> task(String id) => _guard(() => _remote.task(id));

  @override
  Future<Either<Failure, TaskDetail>> create({
    required String title,
    String? description,
    String? priority,
    String? projectId,
    String? assigneeUserId,
    DateTime? dueDate,
  }) =>
      _guard(() => _remote.create(
            title: title,
            description: description,
            priority: priority,
            projectId: projectId,
            assigneeUserId: assigneeUserId,
            dueDate: dueDate,
          ));

  @override
  Future<Either<Failure, TaskDetail>> update(
    String id, {
    String? title,
    String? description,
    String? status,
    String? priority,
    String? projectId,
    String? assigneeUserId,
    DateTime? dueDate,
  }) =>
      _guard(() => _remote.update(
            id,
            title: title,
            description: description,
            status: status,
            priority: priority,
            projectId: projectId,
            assigneeUserId: assigneeUserId,
            dueDate: dueDate,
          ));

  @override
  Future<Either<Failure, Unit>> remove(String id) => _guard(() async {
        await _remote.remove(id);
        return unit;
      });

  @override
  Future<Either<Failure, List<TaskAttachment>>> attachments(String taskId) =>
      _guard(() => _remote.attachments(taskId));

  @override
  Future<Either<Failure, String>> attachmentUrl(String id) =>
      _guard(() => _remote.attachmentUrl(id));
}
