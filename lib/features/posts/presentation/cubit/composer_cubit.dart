import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../domain/entities/post_activity.dart';
import '../../domain/entities/social_post.dart';
import '../../domain/usecases/social_post_usecases.dart';

/// The picture or video of the post that is being made.
sealed class ComposerMedia {
  const ComposerMedia();
}

class NoMedia extends ComposerMedia {
  const NoMedia();
}

/// Already on the server.
class SavedMedia extends ComposerMedia {
  const SavedMedia(this.url, {this.cover});
  final String url;
  final String? cover;
  bool get isVideo => isVideoLink(url);
}

class PictureMedia extends ComposerMedia {
  const PictureMedia(this.jpeg, {this.shape});
  final List<int> jpeg;

  /// Its width by its height, when it could be read.
  final double? shape;
}

/// [cover] is a picture out of the video, [coverAt] seconds in.
class VideoMedia extends ComposerMedia {
  const VideoMedia(this.video, this.step, {this.cover, this.coverAt = 0, this.ready});
  final VideoFile video;
  final VideoStep step;
  final List<int>? cover;
  final double coverAt;

  /// The part that goes out, once it is made.
  final String? ready;

  VideoMedia copyWith({VideoStep? step, List<int>? cover, double? coverAt, String? ready}) =>
      VideoMedia(video, step ?? this.step,
          cover: cover ?? this.cover, coverAt: coverAt ?? this.coverAt, ready: ready ?? this.ready);
}

sealed class VideoStep {
  const VideoStep();
}

/// [part] of 0 to 1.
class VideoShrinking extends VideoStep {
  const VideoShrinking(this.part);
  final double part;
}

class VideoUploading extends VideoStep {
  const VideoUploading(this.part);
  final double part;
}

class VideoUploaded extends VideoStep {
  const VideoUploaded(this.url);
  final String url;
}

class VideoStuck extends VideoStep {
  const VideoStuck(this.failure);
  final Failure failure;
}

/// What the last video could not be used for.
enum VideoRefusal { tooShort, tooLong, tooBig, unreadable }

class ComposerState {
  const ComposerState({
    required this.kind,
    required this.channelIds,
    this.media = const NoMedia(),
    this.opening = false,
    this.refusal,
    this.sending,
    this.failure,
    this.done,
  });

  final PostKind kind;
  final Set<String> channelIds;
  final ComposerMedia media;

  /// A file is being fetched or read.
  final bool opening;
  final VideoRefusal? refusal;
  final PostSend? sending;
  final Failure? failure;

  /// The post as the server has it, once it was sent.
  final SocialPost? done;

  bool get hasVideo => switch (media) { VideoMedia() => true, SavedMedia(:final bool isVideo) => isVideo, _ => false };
  bool get hasPicture =>
      switch (media) { PictureMedia() => true, SavedMedia(:final bool isVideo) => !isVideo, _ => false };
  double? get pictureShape => switch (media) { PictureMedia(:final double? shape) => shape, _ => null };
  VideoFile? get video => switch (media) { VideoMedia(:final VideoFile video) => video, _ => null };

  /// The video is still on its way, so nothing can be sent.
  bool get waitsForVideo => switch (media) { VideoMedia(:final VideoStep step) => step is! VideoUploaded, _ => false };

  ComposerState copyWith({
    PostKind? kind,
    Set<String>? channelIds,
    ComposerMedia? media,
    bool? opening,
    VideoRefusal? Function()? refusal,
    PostSend? Function()? sending,
    Failure? Function()? failure,
    SocialPost? done,
  }) =>
      ComposerState(
        kind: kind ?? this.kind,
        channelIds: channelIds ?? this.channelIds,
        media: media ?? this.media,
        opening: opening ?? this.opening,
        refusal: refusal == null ? this.refusal : refusal(),
        sending: sending == null ? this.sending : sending(),
        failure: failure == null ? this.failure : failure(),
        done: done ?? this.done,
      );
}

/// The part of a picture that goes out, and its width by its height.
typedef CutPicture = ({List<int> bytes, double shape});

/// Makes or changes one post.
class ComposerCubit extends Cubit<ComposerState> {
  ComposerCubit(this._prepare, this._send, this._write, this._unfinished,
      {required List<String> channels, SocialPost? post})
      : _id = post?.id,
        super(ComposerState(
          kind: post?.kind ?? PostKind.post,
          channelIds: <String>{
            if (post == null || post.channelIds.isEmpty) ...channels else ...post.channelIds.where(channels.contains),
          },
          media: post?.mediaUrl == null ? const NoMedia() : SavedMedia(post!.mediaUrl!, cover: post.coverUrl),
        ));

  final PrepareMedia _prepare;
  final SendMedia _send;
  final WritePost _write;
  final UnfinishedPosts _unfinished;

  /// Known once the server has the post: the next try changes that one.
  String? _id;

  /// Another file was chosen meanwhile: what the old one reports is dropped.
  int _turn = 0;

  /// Where the video is or will be; kept in case the app is closed.
  String? _address;
  (List<int>, String)? _sentPicture;

  void setKind(PostKind kind) => emit(state.copyWith(kind: kind, failure: () => null));

  void toggle(String channelId) => emit(state.copyWith(channelIds: <String>{
        for (final String id in state.channelIds)
          if (id != channelId) id,
        if (!state.channelIds.contains(channelId)) channelId,
      }));

  /// While the phone fetches the file, from iCloud for example.
  void opening(bool on) => emit(state.copyWith(opening: on, refusal: () => null));

  /// [choose] asks which part of it; null when the person went back.
  Future<void> usePicture(List<int> bytes, {Future<CutPicture?> Function(List<int> jpeg)? choose}) async {
    final int turn = await _clear(opening: true);
    Either<Failure, List<int>> r = await _prepare.jpeg(bytes);
    if (isClosed || turn != _turn) return;
    double? shape;
    if (r.toNullable() case final List<int> whole when choose != null) {
      final CutPicture? part = await choose(whole);
      if (isClosed || turn != _turn) return;
      if (part == null) return emit(state.copyWith(opening: false));
      shape = part.shape;
      if (!identical(part.bytes, whole)) r = await _prepare.jpeg(part.bytes);
      if (isClosed || turn != _turn) return;
    }
    r.fold(
      (_) => emit(state.copyWith(opening: false, refusal: () => VideoRefusal.unreadable)),
      (List<int> jpeg) => emit(state.copyWith(
        opening: false,
        media: PictureMedia(jpeg, shape: shape),
        kind: state.kind == PostKind.reel ? PostKind.post : null,
      )),
    );
  }

  /// The picture of [seconds] into a video that is not chosen yet.
  Future<List<int>?> still(VideoFile video, double seconds) async =>
      (await _prepare.frame(video.path, seconds)).toNullable();

  /// The video is made smaller and uploaded at once, while the person writes.
  /// [choose] asks which part of it; null when the person went back.
  Future<void> useVideo(String path,
      {required String title, Future<VideoFile?> Function(VideoFile whole)? choose}) async {
    final int turn = await _clear(opening: true);
    final Either<Failure, VideoFile> looked = await _prepare.look(path);
    if (isClosed || turn != _turn) return;
    VideoFile? video = looked.toNullable();
    final VideoRefusal? no = video == null
        ? VideoRefusal.unreadable
        : video.tooShort
            ? VideoRefusal.tooShort
            : video.tooLong && choose == null
                ? VideoRefusal.tooLong
                : null;
    if (no != null) return emit(state.copyWith(opening: false, refusal: () => no));
    if (choose != null) {
      video = await choose(video!);
      if (isClosed || turn != _turn) return;
      if (video == null) return emit(state.copyWith(opening: false));
    }
    const double at = 1;
    emit(state.copyWith(
      opening: false,
      media: VideoMedia(video!, const VideoShrinking(0), coverAt: at),
      kind: state.kind == PostKind.post ? PostKind.reel : null,
    ));
    unawaited(cover(at));
    await _upload(video, title, turn);
  }

  Future<void> again({required String title}) async {
    final ComposerMedia m = state.media;
    if (m is VideoMedia && m.step is VideoStuck) await _upload(m.video, title, _turn);
  }

  Future<void> _upload(VideoFile video, String title, int turn) async {
    bool gone() => isClosed || turn != _turn;
    void step(VideoStep s) {
      final ComposerMedia m = state.media;
      if (!gone() && m is VideoMedia) emit(state.copyWith(media: m.copyWith(step: s)));
    }

    step(const VideoShrinking(0));
    final Either<Failure, VideoFile> small = await _prepare.video(video, (double p) => step(VideoShrinking(p)));
    if (gone()) return;
    final VideoFile? ready = small.toNullable();
    if (ready == null) return step(VideoStuck(small.getLeft().toNullable()!));
    if (ready.bytes > VideoFile.maxBytes) {
      return emit(state.copyWith(media: const NoMedia(), refusal: () => VideoRefusal.tooBig));
    }
    if (state.media case final VideoMedia m) emit(state.copyWith(media: m.copyWith(ready: ready.path)));
    step(const VideoUploading(0));
    final Either<Failure, String> r = await _send.video(
      ready,
      title: title,
      onPart: (double p) => step(VideoUploading(p)),
      onAddress: (String url) {
        if (!gone()) _address = url;
      },
    );
    if (gone()) return;
    step(r.fold(VideoStuck.new, VideoUploaded.new));
  }

  int _coverTurn = 0;

  /// Another picture out of the video as its cover.
  Future<void> cover(double at) async {
    final ComposerMedia m = state.media;
    if (m is! VideoMedia) return;
    final int turn = ++_coverTurn;
    emit(state.copyWith(media: m.copyWith(coverAt: at)));
    final Either<Failure, List<int>> r = await _prepare.frame(m.video.path, m.video.from + at);
    final ComposerMedia now = state.media;
    if (isClosed || turn != _coverTurn || now is! VideoMedia || now.video != m.video) return;
    r.fold((_) {}, (List<int> jpeg) => emit(state.copyWith(media: now.copyWith(cover: jpeg))));
  }

  Future<void> removeMedia() async {
    await _clear(opening: false);
  }

  Future<int> _clear({required bool opening}) async {
    final int turn = ++_turn;
    final ComposerMedia old = state.media;
    _address = null;
    emit(state.copyWith(media: const NoMedia(), opening: opening, refusal: () => null, failure: () => null));
    if (old is VideoMedia) {
      await _send.stop();
      await _unfinished.forget();
    }
    return turn;
  }

  /// The same content once more, as a post of its own.
  void asCopy() => _id = null;

  List<int>? _keptPicture;
  bool _left = false;

  /// While the person writes, and when the app goes to the background, where the
  /// phone may close it.
  Future<void> keep(String caption, DateTime now) async {
    bool over() => _left || state.done != null;
    if (over()) return;
    final ComposerMedia m = state.media;
    if (caption.trim().isEmpty && m is NoMedia) return _unfinished.forget();
    final List<int>? picture = m is PictureMedia ? m.jpeg : null;
    if (!identical(picture, _keptPicture)) {
      _keptPicture = picture;
      await _unfinished.keepPicture(picture);
      if (over()) return _unfinished.forget();
    }
    await _unfinished.keep(UnfinishedPost(
      postId: _id,
      startedAt: now,
      videoLost: m is VideoMedia && _address == null,
      content: PostContent(
        kind: state.kind,
        channelIds: state.channelIds.toList(),
        caption: caption,
        mediaUrl: m is SavedMedia ? m.url : _address,
        coverUrl: m is SavedMedia ? m.cover : null,
      ),
    ));
  }

  /// The post of last time. Its text, and whether its video arrived when it had
  /// one; null when there is none.
  Future<({String caption, bool hadVideo, bool arrived})?> restore(DateTime now) async {
    final ({UnfinishedPost post, bool arrived})? r = await _unfinished.take(now);
    if (isClosed || r == null || state.media is! NoMedia) return null;
    final PostContent c = r.post.content;
    final List<int>? picture = r.post.picture;
    _id = r.post.postId;
    emit(state.copyWith(
      kind: c.kind,
      channelIds: c.channelIds.toSet(),
      media: picture != null
          ? PictureMedia(picture)
          : r.arrived && c.mediaUrl != null
              ? SavedMedia(c.mediaUrl!, cover: c.coverUrl)
              : null,
    ));
    return (caption: c.caption, hadVideo: r.post.videoLost || isVideoLink(c.mediaUrl), arrived: r.arrived);
  }

  Future<void> send(PostSend how, String caption, {DateTime? at}) async {
    if (state.sending != null || state.waitsForVideo) return;
    emit(state.copyWith(sending: () => how, failure: () => null));
    final ({String? url, String? cover, Failure? failure}) media = await _mediaLinks();
    if (isClosed) return;
    if (media.failure != null) return _failed(media.failure!);
    final Written w = await _write(
      PostContent(
        kind: state.kind,
        channelIds: state.channelIds.toList(),
        caption: caption,
        mediaUrl: media.url,
        coverUrl: media.cover,
      ),
      how,
      id: _id,
      at: at,
    );
    _id = w.id ?? _id;
    if (w.result.isRight()) unawaited(_unfinished.forget());
    if (isClosed) return;
    w.result.fold(_failed, (SocialPost p) => emit(state.copyWith(sending: () => null, done: p)));
  }

  void _failed(Failure f) => emit(state.copyWith(sending: () => null, failure: () => f));

  Future<({String? url, String? cover, Failure? failure})> _mediaLinks() async {
    switch (state.media) {
      case NoMedia():
        return (url: null, cover: null, failure: null);
      case SavedMedia(:final String url, :final String? cover):
        return (url: url, cover: cover, failure: null);
      case PictureMedia(:final List<int> jpeg):
        final (String? url, Failure? f) = await _picture(jpeg);
        return (url: url, cover: null, failure: f);
      case VideoMedia(:final VideoStep step, :final List<int>? cover):
        if (cover == null) return (url: (step as VideoUploaded).url, cover: null, failure: null);
        final (String? url, Failure? f) = await _picture(cover);
        return (url: (step as VideoUploaded).url, cover: url, failure: f);
    }
  }

  /// A second try does not upload the same picture again.
  Future<(String?, Failure?)> _picture(List<int> jpeg) async {
    if (_sentPicture case (final List<int> same, final String url) when identical(same, jpeg)) return (url, null);
    final Either<Failure, String> r = await _send.picture(jpeg);
    return r.fold((Failure f) => (null, f), (String url) {
      _sentPicture = (jpeg, url);
      return (url, null);
    });
  }

  /// The person leaves without the post.
  Future<void> drop() async {
    _left = true;
    _turn++;
    if (state.media is VideoMedia) await _send.stop();
    await _unfinished.forget();
  }
}
