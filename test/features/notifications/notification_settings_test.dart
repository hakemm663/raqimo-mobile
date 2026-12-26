import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/settings/local_settings_store.dart';
import 'package:raqimo/core/usecases/usecase.dart';
import 'package:raqimo/features/notifications/domain/entities/app_notification.dart';
import 'package:raqimo/features/notifications/domain/entities/attention_item.dart';
import 'package:raqimo/features/notifications/domain/entities/live_notification.dart';
import 'package:raqimo/features/notifications/domain/entities/notification_settings.dart';
import 'package:raqimo/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:raqimo/features/notifications/domain/usecases/notification_settings_usecases.dart';

class _FakeRepo implements NotificationsRepository {
  bool osGranted;
  _FakeRepo({this.osGranted = true});

  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications() async => right([]);
  @override
  Future<Either<Failure, List<AttentionItem>>> getAttention() async => right(const <AttentionItem>[]);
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
  Future<bool> isOsPermissionGranted() async => osGranted;
}

void main() {
  group('NotificationSettings entity', () {
    test('isTypeEnabled defaults to true for unknown type', () {
      const settings = NotificationSettings(
        masterEnabled: true,
        typeToggles: {},
        osPermissionGranted: true,
      );
      expect(settings.isTypeEnabled(NotificationType.invoiceViewed), true);
    });

    test('isTypeEnabled returns stored value', () {
      const settings = NotificationSettings(
        masterEnabled: true,
        typeToggles: {NotificationType.invoiceViewed: false},
        osPermissionGranted: true,
      );
      expect(settings.isTypeEnabled(NotificationType.invoiceViewed), false);
    });

    test('copyWith preserves unspecified fields', () {
      const original = NotificationSettings(
        masterEnabled: true,
        typeToggles: {},
        osPermissionGranted: true,
      );
      final updated = original.copyWith(masterEnabled: false);
      expect(updated.masterEnabled, false);
      expect(updated.osPermissionGranted, true);
    });
  });

  group('NotificationType', () {
    test('fromValue returns correct enum', () {
      expect(NotificationType.fromValue('invoice_viewed'),
          NotificationType.invoiceViewed);
      expect(NotificationType.fromValue('unknown'), isNull);
    });

    test('all 8 types are covered', () {
      expect(NotificationType.values, hasLength(8));
    });
  });

  group('GetNotificationSettings', () {
    test('returns settings with OS permission from repository', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = LocalSettingsStore(prefs);
      final repo = _FakeRepo(osGranted: true);
      final uc = GetNotificationSettings(store, repo);
      final result = await uc(const NoParams());
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('expected right'),
        (s) {
          expect(s.osPermissionGranted, true);
          expect(s.masterEnabled, true); // default
          expect(s.typeToggles, hasLength(NotificationType.values.length));
        },
      );
    });

    test('OS denied — osPermissionGranted is false', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = LocalSettingsStore(prefs);
      final repo = _FakeRepo(osGranted: false);
      final uc = GetNotificationSettings(store, repo);
      final result = await uc(const NoParams());
      result.fold(
        (_) => fail('expected right'),
        (s) => expect(s.osPermissionGranted, false),
      );
    });
  });

  group('UpdateNotificationType', () {
    test('persists toggle to prefs', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = LocalSettingsStore(prefs);
      final uc = UpdateNotificationType(store);
      final result = await uc(const UpdateNotificationTypeParams(
        type: NotificationType.overdueAlert,
        enabled: false,
      ));
      expect(result.isRight(), true);
      expect(store.getNotificationTypeEnabled('overdue_alert'), false);
    });
  });
}
