import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../features/workspace/domain/entities/workspace_entities.dart'
    show WorkTask;
import '../entities/task_move.dart';
import '../repositories/task_move_repository.dart';

/// Moves a Kanban card to [status] at [index].
/// NOTE: status-only updates (without board position) use SetTaskStatus in workspace.
/// This use case calls POST /work/tasks/{id}/move which requires both status AND index.
class MoveTask implements UseCase<WorkTask, TaskMoveParams> {
  const MoveTask(this._r);
  final TaskMoveRepository _r;
  @override
  Future<Either<Failure, WorkTask>> call(TaskMoveParams p) {
    if (p.index < 0 || p.index > 100000) {
      return Future.value(left(const ValidationFailure('index')));
    }
    return _r.move(p);
  }
}
