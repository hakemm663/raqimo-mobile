import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/attention_item.dart';
import '../../domain/entities/live_notification.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_realtime_data_source.dart';
import '../datasources/notifications_remote_data_source.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._remote, this._realtime);
  final NotificationsRemoteDataSource _remote;
  final NotificationsRealtimeDataSource _realtime;

  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications() => _guard(_remote.getNotifications);

  @override
  Future<Either<Failure, List<AttentionItem>>> getAttention() => _guard(() async {
        final List<AttentionItem> items = await _remote.getAttention();
        // De-dupe by id, keeping the first (backend order = urgent first), so
        // the home "Today" list never shows the same thing twice.
        final Set<String> seen = <String>{};
        return items.where((AttentionItem i) => seen.add(i.id)).toList(growable: false);
      });

  @override
  Future<Either<Failure, Unit>> markRead(String id) => _guard(() async {
        await _remote.markRead(id);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> markAllRead() => _guard(() async {
        await _remote.markAllRead();
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> registerDevice() => _guard(() async {
        await _remote.registerDevice();
        return unit;
      });

  @override
  Future<Either<Failure, bool>> requestPermission() =>
      _guard(_remote.requestPermission);

  @override
  Future<Either<Failure, Unit>> unregisterDevice() => _guard(() async {
        await _remote.unregisterDevice();
        return unit;
      });

  @override
  Stream<void> get pushes => _remote.pushes;

  @override
  Stream<LiveNotification> get liveInserts => _realtime.inserts;

  @override
  Future<Either<Failure, Unit>> setLiveActive(bool active) => _guard(() async {
        active ? _realtime.start() : _realtime.stop();
        return unit;
      });

  @override
  Future<bool> isOsPermissionGranted() => _remote.isOsPermissionGranted();

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return right(await run());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      // Push plugin errors (no Google Play services, simulator) are not fatal.
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
