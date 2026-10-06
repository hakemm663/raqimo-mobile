import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/settings/local_settings_store.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/notification_settings.dart';
import '../repositories/notifications_repository.dart';
import 'notifications_usecases.dart';

/// Reads the current notification preferences from SharedPreferences and
/// reflects the live OS permission status from the repository.
class GetNotificationSettings
    implements UseCase<NotificationSettings, NoParams> {
  const GetNotificationSettings(this._store, this._repository);
  final LocalSettingsStore _store;
  final NotificationsRepository _repository;

  @override
  Future<Either<Failure, NotificationSettings>> call(NoParams _) async {
    try {
      final osGranted = await _repository.isOsPermissionGranted();

      final toggles = <NotificationType, bool>{};
      for (final type in NotificationType.values) {
        toggles[type] = _store.getNotificationTypeEnabled(type.value);
      }

      return right(NotificationSettings(
        masterEnabled: _store.notificationsEnabled,
        typeToggles: toggles,
        osPermissionGranted: osGranted,
      ));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}

class UpdateNotificationMasterParams {
  const UpdateNotificationMasterParams({required this.enabled});
  final bool enabled;
}

/// Persists the master toggle and registers/unregisters the FCM token so
/// the backend stops sending pushes immediately when the user opts out.
class UpdateNotificationMaster
    implements UseCase<Unit, UpdateNotificationMasterParams> {
  const UpdateNotificationMaster(
    this._store,
    this._registerDevice,
    this._unregisterDevice,
  );

  final LocalSettingsStore _store;
  final RegisterPushDevice _registerDevice;
  final UnregisterPushDevice _unregisterDevice;

  @override
  Future<Either<Failure, Unit>> call(
      UpdateNotificationMasterParams p) async {
    try {
      await _store.setNotificationsEnabled(p.enabled);
      if (p.enabled) {
        await _registerDevice(const NoParams());
      } else {
        await _unregisterDevice(const NoParams());
      }
      return right(unit);
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}

class UpdateNotificationTypeParams {
  const UpdateNotificationTypeParams({
    required this.type,
    required this.enabled,
  });
  final NotificationType type;
  final bool enabled;
}

/// Persists one per-type toggle.
///
/// The backend has no per-type settings endpoint — preferences are stored
/// locally in SharedPreferences. The UI is responsible for silently ignoring
/// push payloads whose type is toggled off (the payload still arrives from
/// the OS but the app should not display it).
class UpdateNotificationType
    implements UseCase<Unit, UpdateNotificationTypeParams> {
  const UpdateNotificationType(this._store);
  final LocalSettingsStore _store;

  @override
  Future<Either<Failure, Unit>> call(UpdateNotificationTypeParams p) async {
    try {
      await _store.setNotificationTypeEnabled(p.type.value, p.enabled);
      return right(unit);
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
