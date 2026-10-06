import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/app_notification.dart';
import '../repositories/notifications_repository.dart';

class GetNotifications implements UseCase<List<AppNotification>, NoParams> {
  const GetNotifications(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Either<Failure, List<AppNotification>>> call(NoParams _) => _repository.getNotifications();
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
