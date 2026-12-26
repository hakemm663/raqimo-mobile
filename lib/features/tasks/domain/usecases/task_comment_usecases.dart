import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/task_comment.dart';
import '../repositories/task_comment_repository.dart';

class GetTaskComments implements UseCase<List<TaskComment>, String> {
  const GetTaskComments(this._r);
  final TaskCommentRepository _r;
  @override
  Future<Either<Failure, List<TaskComment>>> call(String taskId) =>
      _r.comments(taskId);
}

class AddTaskComment
    implements
        UseCase<TaskComment,
            ({String taskId, String body, String? parentCommentId, List<String> mentions})> {
  const AddTaskComment(this._r);
  final TaskCommentRepository _r;
  @override
  Future<Either<Failure, TaskComment>> call(
      ({String taskId, String body, String? parentCommentId, List<String> mentions}) p) {
    final String body = p.body.trim();
    if (body.isEmpty) {
      return Future.value(left(const ValidationFailure('body')));
    }
    if (body.length > 4000) {
      return Future.value(left(const ValidationFailure('body')));
    }
    return _r.addComment(
      p.taskId,
      body: body,
      parentCommentId: p.parentCommentId,
      mentions: p.mentions,
    );
  }
}

class UpdateTaskComment
    implements UseCase<TaskComment, ({String commentId, String body})> {
  const UpdateTaskComment(this._r);
  final TaskCommentRepository _r;
  @override
  Future<Either<Failure, TaskComment>> call(({String commentId, String body}) p) {
    final String body = p.body.trim();
    if (body.isEmpty || body.length > 4000) {
      return Future<Either<Failure, TaskComment>>.value(left(const ValidationFailure('body')));
    }
    return _r.updateComment(p.commentId, body: body);
  }
}

class DeleteTaskComment implements UseCase<Unit, String> {
  const DeleteTaskComment(this._r);
  final TaskCommentRepository _r;
  @override
  Future<Either<Failure, Unit>> call(String commentId) =>
      _r.deleteComment(commentId);
}
