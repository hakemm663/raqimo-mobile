import 'dart:async';

import 'package:fpdart/fpdart.dart' show Either, Unit;

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/social_post.dart';
import '../../domain/usecases/social_post_usecases.dart';

/// [canWrite]: may save drafts. [canPublish]: may also plan and publish.
typedef PostsData = ({List<SocialPost> posts, bool canWrite, bool canPublish});

/// The posts of the business. While Meta prepares one, it looks again by itself.
class PostsCubit extends LoadCubit<PostsData> {
  PostsCubit(super.access, this._get, this._write, this._remove, this._share);
  final GetPosts _get;
  final WritePost _write;
  final RemovePost _remove;
  final ShareToStatus _share;

  static const Duration again = Duration(seconds: 10);
  Timer? _timer;

  @override
  Future<Either<Failure, PostsData>> fetch(WorkspaceAccess? access) async {
    _timer?.cancel();
    final Either<Failure, List<SocialPost>> r = await _get();
    final List<SocialPost> posts = r.toNullable() ?? <SocialPost>[...?_shown?.posts];
    if (!isClosed && posts.any((SocialPost p) => p.status == PostStatus.publishing)) {
      _timer = Timer(again, () => unawaited(load(quiet: true)));
    }
    return r.map((List<SocialPost> posts) => (
          posts: posts,
          canWrite: access?.answersChats ?? false,
          canPublish: access?.isManager ?? false,
        ));
  }

  PostsData? get _shown => switch (state) { LoadDone<PostsData>(:final PostsData data) => data, _ => null };

  SocialPost? post(String id) => _shown?.posts.where((SocialPost p) => p.id == id).firstOrNull;

  Future<Either<Failure, SocialPost>> publish(SocialPost p) async {
    final Either<Failure, SocialPost> r = await _write.publish(p.id);
    if (!isClosed) unawaited(load(quiet: true));
    return r;
  }

  Future<Either<Failure, StatusFile?>> statusFile(SocialPost p) => _share.file(p);

  /// False when the phone's share window has to do it.
  Future<bool> openWhatsApp(StatusFile? file, String? text) => _share.open(file, text);

  /// Null when it is gone.
  Future<Failure?> remove(SocialPost p) async {
    final Either<Failure, Unit> r = await _remove(p.id);
    if (!isClosed) unawaited(load(quiet: true));
    return r.getLeft().toNullable();
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
