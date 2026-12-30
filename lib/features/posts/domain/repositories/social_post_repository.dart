import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/social_post.dart';

abstract interface class SocialPostRepository {
  Future<Either<Failure, List<SocialPost>>> posts();

  /// Saves a new draft.
  Future<Either<Failure, SocialPost>> create(PostContent content);

  /// Changes a post that is not out yet. With [at] it is planned, without it
  /// becomes a draft.
  Future<Either<Failure, SocialPost>> update(String id, PostContent content, {DateTime? at});
  Future<Either<Failure, SocialPost>> publish(String id);
  Future<Either<Failure, Unit>> remove(String id);

  Future<UnfinishedPost?> unfinished();
  Future<void> keepUnfinished(UnfinishedPost? post);

  /// Apart from the text, which is written again and again.
  Future<void> keepUnfinishedPicture(List<int>? jpeg);
}
