import 'dart:convert';

import 'package:fpdart/fpdart.dart';

import '../../../core/api/guard_api.dart';
import '../../../core/cache/snapshot_store.dart';
import '../../../core/error/failures.dart';
import '../domain/entities/social_post.dart';
import '../domain/repositories/social_post_repository.dart';
import 'social_post_model.dart';
import 'social_post_remote_data_source.dart';

class SocialPostRepositoryImpl implements SocialPostRepository {
  const SocialPostRepositoryImpl(this._remote, this._store);
  final SocialPostRemoteDataSource _remote;

  /// Kept for this person and business only, and gone after signing out.
  final SnapshotStore _store;
  static const String _key = 'unfinished_post';
  static const String _pictureKey = 'unfinished_picture';

  @override
  Future<Either<Failure, List<SocialPost>>> posts() => guardApi(_remote.posts);
  @override
  Future<Either<Failure, SocialPost>> create(PostContent content) => guardApi(() => _remote.create(content));
  @override
  Future<Either<Failure, SocialPost>> update(String id, PostContent content, {DateTime? at}) =>
      guardApi(() => _remote.update(id, content, at));
  @override
  Future<Either<Failure, SocialPost>> publish(String id) => guardApi(() => _remote.publish(id));
  @override
  Future<Either<Failure, Unit>> remove(String id) => guardApiUnit(() => _remote.remove(id));

  @override
  Future<UnfinishedPost?> unfinished() async =>
      unfinishedFromJson(await _store.read(_key), picture: await _store.read(_pictureKey));
  @override
  Future<void> keepUnfinished(UnfinishedPost? post) => _store.write(_key, post == null ? null : unfinishedToJson(post));
  @override
  Future<void> keepUnfinishedPicture(List<int>? jpeg) =>
      _store.write(_pictureKey, jpeg == null ? null : base64Encode(jpeg));
}
