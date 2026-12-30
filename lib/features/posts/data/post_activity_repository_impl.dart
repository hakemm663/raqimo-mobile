import 'package:fpdart/fpdart.dart';

import '../../../core/api/guard_api.dart';
import '../../../core/error/failures.dart';
import '../domain/entities/post_activity.dart';
import '../domain/entities/post_comment.dart';
import '../domain/repositories/post_activity_repository.dart';
import 'post_activity_remote_data_source.dart';

class PostActivityRepositoryImpl implements PostActivityRepository {
  const PostActivityRepositoryImpl(this._remote);
  final PostActivityRemoteDataSource _remote;

  @override
  Future<Either<Failure, SocialActivity>> activity(int days) => guardApi(() => _remote.activity(days));
  @override
  Future<Either<Failure, Unit>> sync() => guardApiUnit(_remote.sync);
  @override
  Future<Either<Failure, Unit>> setMode(String channelId, CommentMode mode) =>
      guardApiUnit(() => _remote.setMode(channelId, mode));
  @override
  Future<Either<Failure, CommentPage>> comments(CommentQuery query, {DateTime? before}) =>
      guardApi(() => _remote.comments(query, before: before));
  @override
  Future<Either<Failure, PostComment>> reply(String id, String text) => guardApi(() => _remote.reply(id, text));
  @override
  Future<Either<Failure, PostComment>> suggest(String id) => guardApi(() => _remote.suggest(id));
  @override
  Future<Either<Failure, PostComment>> hide(String id, {required bool hidden}) =>
      guardApi(() => _remote.hide(id, hidden: hidden));
  @override
  Future<Either<Failure, PostComment>> close(String id) => guardApi(() => _remote.close(id));
}
