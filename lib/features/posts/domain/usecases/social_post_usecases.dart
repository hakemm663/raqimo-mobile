import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/social_post.dart';
import '../repositories/post_media_repository.dart';
import '../repositories/social_post_repository.dart';

class GetPosts {
  const GetPosts(this._repository);
  final SocialPostRepository _repository;
  Future<Either<Failure, List<SocialPost>>> call() => _repository.posts();
}

class RemovePost {
  const RemovePost(this._repository);
  final SocialPostRepository _repository;
  Future<Either<Failure, Unit>> call(String id) => _repository.remove(id);
}

/// [id] is known as soon as the server has the post, also when a later step
/// failed: the next try goes on with the same post, so it never goes out twice.
typedef Written = ({String? id, Either<Failure, SocialPost> result});

/// Saves a post, and plans or publishes it. It is always saved as a draft first:
/// an answer that gets lost then leaves one post behind, not two on the page.
class WritePost {
  const WritePost(this._repository);
  final SocialPostRepository _repository;

  Future<Written> call(PostContent content, PostSend send, {String? id, DateTime? at}) async {
    final DateTime? plan = send == PostSend.schedule ? at : null;
    Either<Failure, SocialPost> r =
        id == null ? await _repository.create(content) : await _repository.update(id, content, at: plan);
    final String? known = id ?? r.toNullable()?.id;
    if (known == null) return (id: null, result: r);
    if (r.isRight()) {
      if (send == PostSend.publish) return (id: known, result: await publish(known));
      if (plan != null && id == null) r = await _repository.update(known, content, at: plan);
    }
    return (id: known, result: r.isRight() ? r : await _asItIs(known, r, planned: plan != null));
  }

  Future<Either<Failure, SocialPost>> publish(String id) async => _asItIs(id, await _repository.publish(id));

  /// A failed answer does not mean the post stayed here: the server is asked
  /// before anybody tries again.
  Future<Either<Failure, SocialPost>> _asItIs(String id, Either<Failure, SocialPost> r, {bool planned = false}) async {
    if (r.isRight()) return r;
    final SocialPost? now = (await _repository.posts())
        .toNullable()
        ?.where((SocialPost p) => p.id == id && (!p.isOpen || (planned && p.status == PostStatus.scheduled)))
        .firstOrNull;
    return now == null ? r : right(now);
  }
}

/// The post that was being made when the person or the phone left, once.
class UnfinishedPosts {
  const UnfinishedPosts(this._posts, this._media);
  final SocialPostRepository _posts;
  final PostMediaRepository _media;

  Future<void> keep(UnfinishedPost post) => _posts.keepUnfinished(post);
  Future<void> keepPicture(List<int>? jpeg) => _posts.keepUnfinishedPicture(jpeg);
  Future<void> forget() async {
    await _posts.keepUnfinished(null);
    await _posts.keepUnfinishedPicture(null);
  }

  /// [arrived]: its video, when it has one, is on the server. After a week
  /// nobody remembers the post; the server removes videos without one sooner.
  Future<({UnfinishedPost post, bool arrived})?> take(DateTime now) async {
    final UnfinishedPost? post = await _posts.unfinished();
    if (post == null) return null;
    await forget();
    if (now.difference(post.startedAt) > const Duration(days: 7)) return null;
    final String? url = post.content.mediaUrl;
    return (post: post, arrived: !post.videoLost && (url == null || await _media.isThere(url)));
  }
}

/// Looks at a file and gets it ready.
class PrepareMedia {
  const PrepareMedia(this._repository);
  final PostMediaRepository _repository;
  Future<Either<Failure, VideoFile>> look(String path) => _repository.look(path);
  Future<Either<Failure, List<int>>> jpeg(List<int> bytes) => _repository.jpeg(bytes);
  Future<Either<Failure, List<int>>> frame(String path, double seconds) => _repository.frame(path, seconds);
  Future<Either<Failure, VideoFile>> video(VideoFile video, OnPart onPart) => _repository.prepare(video, onPart);
}

class SendMedia {
  const SendMedia(this._repository);
  final PostMediaRepository _repository;
  Future<Either<Failure, String>> picture(List<int> jpeg) => _repository.sendPicture(jpeg);
  Future<Either<Failure, String>> video(
    VideoFile video, {
    required String title,
    required OnPart onPart,
    required void Function(String url) onAddress,
  }) =>
      _repository.sendVideo(video, title: title, onPart: onPart, onAddress: onAddress);
  Future<void> stop() => _repository.stop();
}

/// Gives a post to WhatsApp, where the person puts it in their Status.
class ShareToStatus {
  const ShareToStatus(this._repository);
  final PostMediaRepository _repository;

  /// Null for a post that is only text.
  Future<Either<Failure, StatusFile?>> file(SocialPost p) async {
    final String? url = p.mediaUrl;
    return url == null ? right(null) : (await _repository.fetch(url)).map((StatusFile f) => f);
  }

  Future<bool> open(StatusFile? file, String? text) => _repository.openWhatsApp(file: file, text: text);
}
