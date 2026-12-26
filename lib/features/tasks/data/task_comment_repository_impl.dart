import 'package:fpdart/fpdart.dart';
import '../../../core/api/backend_api_client.dart';
import '../../../core/error/api_failure.dart';
import '../../../core/error/failures.dart';
import '../domain/entities/task_comment.dart';
import '../domain/repositories/task_comment_repository.dart';
import 'task_comment_remote_data_source.dart';

class TaskCommentRepositoryImpl implements TaskCommentRepository {
  const TaskCommentRepositoryImpl(this._remote);
  final TaskCommentRemoteDataSource _remote;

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
  Future<Either<Failure, List<TaskComment>>> comments(String taskId) =>
      _guard(() => _remote.comments(taskId));

  @override
  Future<Either<Failure, TaskComment>> addComment(
    String taskId, {
    required String body,
    String? parentCommentId,
    List<String> mentions = const <String>[],
  }) =>
      _guard(() => _remote.addComment(taskId,
          body: body, parentCommentId: parentCommentId, mentions: mentions));

  @override
  Future<Either<Failure, TaskComment>> updateComment(String commentId, {required String body}) =>
      _guard(() => _remote.updateComment(commentId, body: body));

  @override
  Future<Either<Failure, Unit>> deleteComment(String commentId) => _guard(() async {
        await _remote.deleteComment(commentId);
        return unit;
      });
}
