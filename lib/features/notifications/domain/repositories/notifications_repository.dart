import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/app_notification.dart';

abstract interface class NotificationsRepository {
  Future<Either<Failure, List<AppNotification>>> getNotifications();
  Future<Either<Failure, Unit>> markRead(String id);
  Future<Either<Failure, Unit>> markAllRead();

  /// Asks for push permission (once) and registers this device's token with
  /// the backend. A device without push configured is not an error.
  Future<Either<Failure, Unit>> registerDevice();

  /// Stop pushes to this device (on sign-out).
  Future<Either<Failure, Unit>> unregisterDevice();

  /// Foreground push messages, as a refresh signal.
  Stream<void> get pushes;

  /// Whether the OS has granted notification permission. Returns false when
  /// Firebase is not configured (e.g. dev builds without google-services).
  Future<bool> isOsPermissionGranted();
}
