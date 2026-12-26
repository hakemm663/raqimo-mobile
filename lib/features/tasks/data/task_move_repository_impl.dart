import 'package:fpdart/fpdart.dart';
import '../../../core/api/backend_api_client.dart';
import '../../../core/error/api_failure.dart';
import '../../../core/error/failures.dart';
import '../../../features/workspace/domain/entities/workspace_entities.dart'
    show WorkTask;
import '../domain/entities/task_move.dart';
import '../domain/repositories/task_move_repository.dart';
import 'task_move_remote_data_source.dart';

class TaskMoveRepositoryImpl implements TaskMoveRepository {
  const TaskMoveRepositoryImpl(this._remote);
  final TaskMoveRemoteDataSource _remote;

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
  Future<Either<Failure, WorkTask>> move(TaskMoveParams params) =>
      _guard(() => _remote.move(params));
}
