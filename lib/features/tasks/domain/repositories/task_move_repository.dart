import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../features/workspace/domain/entities/workspace_entities.dart'
    show WorkTask;
import '../entities/task_move.dart';

abstract interface class TaskMoveRepository {
  /// POST /work/tasks/{id}/move — moves a Kanban card to [status] at [index].
  Future<Either<Failure, WorkTask>> move(TaskMoveParams params);
}
