import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/app_notification.dart';
import '../entities/attention_item.dart';
import '../entities/live_notification.dart';
import '../repositories/notifications_repository.dart';

class GetNotifications implements UseCase<List<AppNotification>, NoParams> {
  const GetNotifications(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Either<Failure, List<AppNotification>>> call(NoParams _) => _repository.getNotifications();
}

/// Loads the manager "needs attention" / home "Today" action list.
class GetAttention implements UseCase<List<AttentionItem>, NoParams> {
  const GetAttention(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Either<Failure, List<AttentionItem>>> call(NoParams _) => _repository.getAttention();
}

class MarkNotificationRead implements UseCase<Unit, String> {
  const MarkNotificationRead(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String id) => _repository.markRead(id);
}

class MarkAllNotificationsRead implements UseCase<Unit, NoParams> {
  const MarkAllNotificationsRead(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams _) => _repository.markAllRead();
}

class RegisterPushDevice implements UseCase<Unit, NoParams> {
  const RegisterPushDevice(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams _) => _repository.registerDevice();
}

/// The one explicit permission ask (from the after-sign-in sheet). Returns
/// whether permission is now granted.
class RequestPushPermission implements UseCase<bool, NoParams> {
  const RequestPushPermission(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Either<Failure, bool>> call(NoParams _) =>
      _repository.requestPermission();
}

class UnregisterPushDevice implements UseCase<Unit, NoParams> {
  const UnregisterPushDevice(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams _) => _repository.unregisterDevice();
}

/// Foreground push messages — a signal to refresh the inbox.
class WatchPushes {
  const WatchPushes(this._repository);
  final NotificationsRepository _repository;

  Stream<void> call() => _repository.pushes;
}

/// Live notifications from Supabase Realtime — a signal to merge the new row
/// into the inbox.
class WatchLiveNotifications {
  const WatchLiveNotifications(this._repository);
  final NotificationsRepository _repository;

  Stream<LiveNotification> call() => _repository.liveInserts;
}

/// Opens (`true`) or closes (`false`) the Realtime socket.
class SetLiveNotifications implements UseCase<Unit, bool> {
  const SetLiveNotifications(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(bool active) =>
      _repository.setLiveActive(active);
}

/// Whether the phone already lets Raqimo show notifications.
class IsPushAllowed implements UseCase<bool, NoParams> {
  const IsPushAllowed(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Either<Failure, bool>> call(NoParams params) async => right(await _repository.isOsPermissionGranted());
}
