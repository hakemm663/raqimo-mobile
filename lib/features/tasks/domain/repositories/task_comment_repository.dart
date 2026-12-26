import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/task_comment.dart';

abstract interface class TaskCommentRepository {
  Future<Either<Failure, List<TaskComment>>> comments(String taskId);
  Future<Either<Failure, TaskComment>> addComment(
    String taskId, {
    required String body,
    String? parentCommentId,
    List<String> mentions,
  });
  Future<Either<Failure, TaskComment>> updateComment(String commentId, {required String body});
  Future<Either<Failure, Unit>> deleteComment(String commentId);
}
