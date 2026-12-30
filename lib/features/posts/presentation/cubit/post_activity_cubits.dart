import 'dart:async';

import 'package:fpdart/fpdart.dart' show Either, Unit;

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/post_activity.dart';
import '../../domain/entities/post_comment.dart';
import '../../domain/usecases/post_activity_usecases.dart';

/// [canSetMode]: only the owner and admins say who answers comments.
typedef ActivityData = ({SocialActivity activity, bool canSetMode});

class SocialActivityCubit extends LoadCubit<ActivityData> {
  SocialActivityCubit(super.access, this._get, this._sync, this._setMode);
  final GetSocialActivity _get;
  final SyncSocialActivity _sync;
  final SetCommentMode _setMode;

  int _days = 30;
  int get days => _days;

  @override
  Future<Either<Failure, ActivityData>> fetch(WorkspaceAccess? access) async =>
      (await _get(_days)).map((SocialActivity a) => (activity: a, canSetMode: access?.isManager ?? false));

  /// Shows what the server has at once, then lets it read Meta and shows that.
  Future<void> open() async {
    await load();
    await _fromMeta();
  }

  Future<void> refresh() async {
    await _fromMeta();
  }

  Future<void> _fromMeta() async {
    if (isClosed) return;
    await _sync();
    if (!isClosed) await load(quiet: true);
  }

  Future<void> show(int days) {
    _days = days;
    return load(quiet: true);
  }

  /// Null when it is saved.
  Future<Failure?> setMode(PostChannel channel, CommentMode mode) async {
    final Either<Failure, Unit> r = await _setMode(channel.id, mode);
    final Failure? failure = r.getLeft().toNullable();
    if (!isClosed && (failure == null || failure is NetworkFailure)) await load(quiet: true);
    return failure;
  }
}

typedef CommentsData = ({List<PostComment> comments, int waiting, bool more, bool canAnswer});

/// Comments of every page in one list, or of one post.
class CommentsCubit extends LoadCubit<CommentsData> {
  CommentsCubit(super.access, this._get, this._answer, {this.postId, this.channelId})
      : _filter = postId == null ? CommentFilter.waiting : CommentFilter.all;
  final GetComments _get;
  final AnswerComment _answer;
  final String? postId;
  final String? channelId;

  CommentFilter _filter;
  CommentFilter get filter => _filter;
  CommentQuery get _query => (filter: _filter, postId: postId, channelId: channelId);

  CommentsData? get _data => switch (state) { LoadDone<CommentsData>(:final CommentsData data) => data, _ => null };

  @override
  Future<Either<Failure, CommentsData>> fetch(WorkspaceAccess? access) async => (await _get(_query)).map(
        (CommentPage p) =>
            (comments: p.comments, waiting: p.waiting, more: p.more, canAnswer: access?.answersChats ?? false),
      );

  Future<void> show(CommentFilter filter) {
    _filter = filter;
    return load();
  }

  Future<Failure?> older() async {
    final CommentsData? d = _data;
    if (d == null || d.comments.isEmpty) return null;
    final LoadState<CommentsData> before = state;
    final Either<Failure, CommentPage> r = await _get(_query, before: d.comments.last.at);
    // Another filter or a reload came in between.
    if (isClosed || state != before) return null;
    return r.fold((Failure f) => f, (CommentPage p) {
      emit(LoadDone<CommentsData>((
        comments: <PostComment>[...d.comments, ...p.comments],
        waiting: d.waiting,
        more: p.more,
        canAnswer: d.canAnswer,
      )));
      return null;
    });
  }

  Future<Either<Failure, PostComment>> reply(PostComment c, String text) => _do(c, _answer.reply(c, text));
  Future<Either<Failure, PostComment>> suggest(PostComment c) => _do(c, _answer.suggest(c));
  Future<Either<Failure, PostComment>> hide(PostComment c) => _do(c, _answer.hide(c));
  Future<Either<Failure, PostComment>> noAnswer(PostComment c) => _do(c, _answer.close(c));

  /// The list is read again when the server changed something, and also when
  /// its answer was lost: a reply may be out.
  Future<Either<Failure, PostComment>> _do(PostComment c, Future<Either<Failure, PostComment>> work) async {
    final Either<Failure, PostComment> r = await work;
    if (!isClosed && r.fold((Failure f) => f is NetworkFailure, (_) => true)) unawaited(load(quiet: true));
    return r;
  }
}
