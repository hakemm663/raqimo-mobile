import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/app_notification.dart';
import '../entities/attention_item.dart';
import '../entities/live_notification.dart';

abstract interface class NotificationsRepository {
  Future<Either<Failure, List<AppNotification>>> getNotifications();

  /// Manager "needs attention" list — the home "Today" action list. De-duped
  /// by [AttentionItem.id] so the same thing never appears twice.
  Future<Either<Failure, List<AttentionItem>>> getAttention();
  Future<Either<Failure, Unit>> markRead(String id);
  Future<Either<Failure, Unit>> markAllRead();

  /// Registers this device's token with the backend when permission is already
  /// granted. Never prompts. A device without push configured is not an error.
  Future<Either<Failure, Unit>> registerDevice();

  /// Prompts for OS notification permission (the one explicit ask). Returns
  /// whether permission is now granted.
  Future<Either<Failure, bool>> requestPermission();

  /// Stop pushes to this device (on sign-out).
  Future<Either<Failure, Unit>> unregisterDevice();

  /// Foreground push messages, as a refresh signal.
  Stream<void> get pushes;

  /// Live notifications for the active business, arriving through Supabase
  /// Realtime — a signal to merge the new row into the inbox with no round
  /// trip. The data layer also publishes the page refresh and the in-app
  /// banner for each one.
  Stream<LiveNotification> get liveInserts;

  /// Opens or closes the Realtime socket. Call with `true` after sign-in and
  /// when returning to the foreground, `false` in the background and on
  /// sign-out. A no-op when push/Realtime is unavailable.
  Future<Either<Failure, Unit>> setLiveActive(bool active);

  /// Whether the OS has granted notification permission. Returns false when
  /// Firebase is not configured (e.g. dev builds without google-services).
  Future<bool> isOsPermissionGranted();
}
