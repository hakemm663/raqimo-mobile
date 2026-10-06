import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/notifications/domain/entities/app_notification.dart';
import 'package:raqimo/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:raqimo/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:raqimo/features/notifications/presentation/cubit/notifications_cubit.dart';

class _FakeRepo implements NotificationsRepository {
  final List<String> calls = <String>[];
  List<AppNotification> items = <AppNotification>[
    AppNotification(id: 'a', type: 'invoice_viewed', titleEn: 'Opened', titleAr: 'فُتحت', bodyEn: '', bodyAr: '', createdAt: DateTime(2026)),
    AppNotification(id: 'b', type: 'payment_received', titleEn: 'Paid', titleAr: 'دُفعت', bodyEn: '', bodyAr: '', createdAt: DateTime(2026), readAt: DateTime(2026)),
  ];

  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications() async => right(items);
  @override
  Future<Either<Failure, Unit>> markRead(String id) async {
    calls.add('read:$id');
    return right(unit);
  }
  @override
  Future<Either<Failure, Unit>> markAllRead() async {
    calls.add('readAll');
    return right(unit);
  }
  @override
  Future<Either<Failure, Unit>> registerDevice() async {
    calls.add('register');
    return right(unit);
  }
  @override
  Future<Either<Failure, Unit>> unregisterDevice() async => right(unit);
  @override
  Stream<void> get pushes => const Stream<void>.empty();
  @override
  Future<bool> isOsPermissionGranted() async => true;
}

NotificationsCubit _cubit(_FakeRepo r) => NotificationsCubit(GetNotifications(r), MarkNotificationRead(r),
    MarkAllNotificationsRead(r), RegisterPushDevice(r), UnregisterPushDevice(r), WatchPushes(r));

void main() {
  test('start loads the inbox, counts unread and registers the device', () async {
    final _FakeRepo repo = _FakeRepo();
    final NotificationsCubit c = _cubit(repo);
    await c.start();
    expect(c.state, isA<NotificationsLoaded>());
    expect(c.state.unread, 1);
    expect(repo.calls, contains('register'));
    await c.close();
  });

  test('markRead clears the badge immediately and tells the backend', () async {
    final _FakeRepo repo = _FakeRepo();
    final NotificationsCubit c = _cubit(repo);
    await c.load();
    await c.markRead('a');
    expect(c.state.unread, 0);
    expect(repo.calls, contains('read:a'));
    await c.close();
  });

  test('reset forgets the previous account', () async {
    final NotificationsCubit c = _cubit(_FakeRepo());
    await c.load();
    await c.reset();
    expect(c.state, isA<NotificationsInitial>());
    await c.close();
  });
}
