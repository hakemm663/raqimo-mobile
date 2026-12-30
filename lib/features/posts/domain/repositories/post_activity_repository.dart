import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/post_activity.dart';
import '../entities/post_comment.dart';

abstract interface class PostActivityRepository {
  Future<Either<Failure, SocialActivity>> activity(int days);

  /// Asks the server to read Meta now.
  Future<Either<Failure, Unit>> sync();
  Future<Either<Failure, Unit>> setMode(String channelId, CommentMode mode);
  Future<Either<Failure, CommentPage>> comments(CommentQuery query, {DateTime? before});

  /// Goes under the comment, where everybody reads it.
  Future<Either<Failure, PostComment>> reply(String id, String text);

  /// Raqimo writes an answer to check. Nothing is sent.
  Future<Either<Failure, PostComment>> suggest(String id);
  Future<Either<Failure, PostComment>> hide(String id, {required bool hidden});
  Future<Either<Failure, PostComment>> close(String id);
}
