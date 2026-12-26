import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart' show WorkTask;
import '../entities/task.dart';
import '../repositories/work_task_repository.dart';

class GetWorkTasks implements UseCase<List<WorkTask>, bool> {
  const GetWorkTasks(this._r);
  final WorkTaskRepository _r;
  @override
  Future<Either<Failure, List<WorkTask>>> call(bool mine) => _r.tasks(mine: mine);
}

class GetTaskProjects implements UseCase<List<TaskProject>, NoParams> {
  const GetTaskProjects(this._r);
  final WorkTaskRepository _r;
  @override
  Future<Either<Failure, List<TaskProject>>> call(NoParams _) => _r.projects();
}

class GetWorkload implements UseCase<Workload, NoParams> {
  const GetWorkload(this._r);
  final WorkTaskRepository _r;
  @override
  Future<Either<Failure, Workload>> call(NoParams _) => _r.workload();
}

class GetTaskDetail implements UseCase<TaskDetail, String> {
  const GetTaskDetail(this._r);
  final WorkTaskRepository _r;
  @override
  Future<Either<Failure, TaskDetail>> call(String id) => _r.task(id);
}

typedef CreateTaskParams = ({
  String title,
  String? description,
  String? priority,
  String? projectId,
  String? assigneeUserId,
  DateTime? dueDate,
});

class CreateWorkTask implements UseCase<TaskDetail, CreateTaskParams> {
  const CreateWorkTask(this._r);
  final WorkTaskRepository _r;
  @override
  Future<Either<Failure, TaskDetail>> call(CreateTaskParams p) {
    final String title = p.title.trim();
    if (title.isEmpty) return Future<Either<Failure, TaskDetail>>.value(left(const ValidationFailure('title')));
    return _r.create(
      title: title,
      description: p.description?.trim(),
      priority: p.priority,
      projectId: p.projectId,
      assigneeUserId: p.assigneeUserId,
      dueDate: p.dueDate,
    );
  }
}

typedef UpdateTaskParams = ({
  String id,
  String? title,
  String? description,
  String? status,
  String? priority,
  String? projectId,
  String? assigneeUserId,
  DateTime? dueDate,
});

class UpdateWorkTask implements UseCase<TaskDetail, UpdateTaskParams> {
  const UpdateWorkTask(this._r);
  final WorkTaskRepository _r;
  @override
  Future<Either<Failure, TaskDetail>> call(UpdateTaskParams p) {
    final String? title = p.title?.trim();
    if (p.title != null && (title?.isEmpty ?? true)) {
      return Future<Either<Failure, TaskDetail>>.value(left(const ValidationFailure('title')));
    }
    return _r.update(
      p.id,
      title: title,
      description: p.description,
      status: p.status,
      priority: p.priority,
      projectId: p.projectId,
      assigneeUserId: p.assigneeUserId,
      dueDate: p.dueDate,
    );
  }
}

class DeleteWorkTask implements UseCase<Unit, String> {
  const DeleteWorkTask(this._r);
  final WorkTaskRepository _r;
  @override
  Future<Either<Failure, Unit>> call(String id) => _r.remove(id);
}

class GetTaskAttachments implements UseCase<List<TaskAttachment>, String> {
  const GetTaskAttachments(this._r);
  final WorkTaskRepository _r;
  @override
  Future<Either<Failure, List<TaskAttachment>>> call(String taskId) => _r.attachments(taskId);
}

class GetTaskAttachmentUrl implements UseCase<String, String> {
  const GetTaskAttachmentUrl(this._r);
  final WorkTaskRepository _r;
  @override
  Future<Either<Failure, String>> call(String id) => _r.attachmentUrl(id);
}
