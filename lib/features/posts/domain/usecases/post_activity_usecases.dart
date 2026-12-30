import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/post_activity.dart';
import '../entities/post_comment.dart';
import '../repositories/post_activity_repository.dart';

class GetSocialActivity {
  const GetSocialActivity(this._repo);
  final PostActivityRepository _repo;

  Future<Either<Failure, SocialActivity>> call(int days) => _repo.activity(days);
}

class SyncSocialActivity {
  const SyncSocialActivity(this._repo);
  final PostActivityRepository _repo;

  Future<Either<Failure, Unit>> call() => _repo.sync();
}

class SetCommentMode {
  const SetCommentMode(this._repo);
  final PostActivityRepository _repo;

  Future<Either<Failure, Unit>> call(String channelId, CommentMode mode) => _repo.setMode(channelId, mode);
}

class GetComments {
  const GetComments(this._repo);
  final PostActivityRepository _repo;

  Future<Either<Failure, CommentPage>> call(CommentQuery query, {DateTime? before}) =>
      _repo.comments(query, before: before);
}

/// What a person does with one comment. Each gives the comment back as it is
/// on the server now.
class AnswerComment {
  const AnswerComment(this._repo);
  final PostActivityRepository _repo;

  Future<Either<Failure, PostComment>> reply(PostComment c, String text) async =>
      (await _repo.reply(c.id, text.trim())).map((PostComment n) => n.withPostOf(c));
  Future<Either<Failure, PostComment>> suggest(PostComment c) async =>
      (await _repo.suggest(c.id)).map((PostComment n) => n.withPostOf(c));
  Future<Either<Failure, PostComment>> hide(PostComment c) async =>
      (await _repo.hide(c.id, hidden: !c.hidden)).map((PostComment n) => n.withPostOf(c));
  Future<Either<Failure, PostComment>> close(PostComment c) async =>
      (await _repo.close(c.id)).map((PostComment n) => n.withPostOf(c));
}
