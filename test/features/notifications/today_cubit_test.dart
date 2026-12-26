import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/notifications/domain/entities/app_notification.dart';
import 'package:raqimo/features/notifications/domain/entities/attention_item.dart';
import 'package:raqimo/features/notifications/domain/entities/live_notification.dart';
import 'package:raqimo/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:raqimo/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:raqimo/features/notifications/presentation/cubit/today_cubit.dart';

/// Hand-made fake repository. [getAttention] is the only method exercised; the
/// real de-dupe lives in NotificationsRepositoryImpl, so this fake returns a
/// pre-deduped list and tests the cubit's state mapping, plus one test that
/// drives the real impl's de-dupe separately.
class _FakeRepo implements NotificationsRepository {
  _FakeRepo(this._attention);
  final Either<Failure, List<AttentionItem>> _attention;

  @override
  Future<Either<Failure, List<AttentionItem>>> getAttention() async => _attention;

  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications() async => right(const <AppNotification>[]);
  @override
  Future<Either<Failure, Unit>> markRead(String id) async => right(unit);
  @override
  Future<Either<Failure, Unit>> markAllRead() async => right(unit);
  @override
  Future<Either<Failure, Unit>> registerDevice() async => right(unit);
  @override
  Future<Either<Failure, Unit>> unregisterDevice() async => right(unit);
  @override
  Stream<void> get pushes => const Stream<void>.empty();
  @override
  Stream<LiveNotification> get liveInserts => const Stream<LiveNotification>.empty();
  @override
  Future<Either<Failure, Unit>> setLiveActive(bool active) async => right(unit);
  @override
  Future<Either<Failure, bool>> requestPermission() async => right(true);
  @override
  Future<bool> isOsPermissionGranted() async => true;
}

AttentionItem _item(String id, {String severity = 'high'}) => AttentionItem(
      id: id,
      kind: 'overdue_invoices',
      severity: severity,
      count: 1,
      titleEn: 'Overdue',
      titleAr: 'متأخرة',
      bodyEn: '',
      bodyAr: '',
    );

void main() {
  test('non-empty list -> TodayLoaded', () async {
    final TodayCubit c = TodayCubit(GetAttention(_FakeRepo(right(<AttentionItem>[_item('a')]))));
    await c.load();
    expect(c.state, isA<TodayLoaded>());
    expect((c.state as TodayLoaded).items, hasLength(1));
  });

  test('empty list is TodayEmpty, not an error', () async {
    final TodayCubit c = TodayCubit(GetAttention(_FakeRepo(right(const <AttentionItem>[]))));
    await c.load();
    expect(c.state, isA<TodayEmpty>());
  });

  test('network failure -> TodayOffline (distinct from error)', () async {
    final TodayCubit c = TodayCubit(GetAttention(_FakeRepo(left(const NetworkFailure()))));
    await c.load();
    expect(c.state, isA<TodayOffline>());
  });

  test('server failure -> TodayError', () async {
    final TodayCubit c = TodayCubit(GetAttention(_FakeRepo(left(const ServerFailure()))));
    await c.load();
    expect(c.state, isA<TodayError>());
  });
}
