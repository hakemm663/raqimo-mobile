import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/social_post.dart';

typedef OnPart = void Function(double part);

/// Pictures and videos on their way from this phone to a post. A file nobody
/// can read is a [ValidationFailure] `unreadable`, one that was stopped `stopped`.
abstract interface class PostMediaRepository {
  Future<Either<Failure, VideoFile>> look(String path);

  /// The picture as the JPEG Instagram takes.
  Future<Either<Failure, List<int>>> jpeg(List<int> bytes);

  /// One picture out of a video, as a JPEG.
  Future<Either<Failure, List<int>>> frame(String path, double seconds);

  /// The chosen part of the video as Meta takes it, small enough to upload.
  Future<Either<Failure, VideoFile>> prepare(VideoFile video, OnPart onPart);

  /// Goes on while the phone is locked. [onAddress] tells where it will be, before
  /// it is there. [title] stands in the notification on Android.
  Future<Either<Failure, String>> sendVideo(
    VideoFile video, {
    required String title,
    required OnPart onPart,
    required void Function(String url) onAddress,
  });
  Future<Either<Failure, String>> sendPicture(List<int> jpeg);
  Future<void> stop();

  /// A copy of a post's picture or video on this phone, to give to another app.
  Future<Either<Failure, StatusFile>> fetch(String url);

  /// False when WhatsApp is not on this phone, or can only be reached through
  /// the phone's share window.
  Future<bool> openWhatsApp({StatusFile? file, String? text});

  /// Whether a video really arrived at [url].
  Future<bool> isThere(String url);
}
