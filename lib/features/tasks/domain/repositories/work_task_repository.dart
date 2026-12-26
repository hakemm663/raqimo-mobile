import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../workspace/domain/entities/workspace_entities.dart' show WorkTask;
import '../entities/task.dart';

/// Reads and writes for tasks, projects, the team workload and attachments.
/// Comments and board moves live in their own repositories.
///
/// On [update], a null argument means "leave this field as it is" — every
/// edit on the detail page sets a value, never clears one.
abstract interface class WorkTaskRepository {
  /// [mine] true → only the caller's tasks; false → the whole team (manager).
  Future<Either<Failure, List<WorkTask>>> tasks({required bool mine});
  Future<Either<Failure, List<TaskProject>>> projects();
  Future<Either<Failure, Workload>> workload();
  Future<Either<Failure, TaskDetail>> task(String id);
  Future<Either<Failure, TaskDetail>> create({
    required String title,
    String? description,
    String? priority,
    String? projectId,
    String? assigneeUserId,
    DateTime? dueDate,
  });
  Future<Either<Failure, TaskDetail>> update(
    String id, {
    String? title,
    String? description,
    String? status,
    String? priority,
    String? projectId,
    String? assigneeUserId,
    DateTime? dueDate,
  });
  Future<Either<Failure, Unit>> remove(String id);
  Future<Either<Failure, List<TaskAttachment>>> attachments(String taskId);
  Future<Either<Failure, String>> attachmentUrl(String id);
}
