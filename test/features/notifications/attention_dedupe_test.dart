import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:raqimo/features/notifications/data/datasources/notifications_realtime_data_source.dart';
import 'package:raqimo/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:raqimo/features/notifications/domain/entities/app_notification.dart';
import 'package:raqimo/features/notifications/domain/entities/attention_item.dart';
import 'package:raqimo/features/notifications/domain/entities/live_notification.dart';

class _FakeRealtime implements NotificationsRealtimeDataSource {
  @override
  Stream<LiveNotification> get inserts => const Stream<LiveNotification>.empty();
  @override
  void start() {}
  @override
  void stop() {}
}

/// Fake data source returning a list with a duplicate id, to prove the
/// repository de-dupes so the home "Today" list never shows an item twice.
class _FakeDs implements NotificationsRemoteDataSource {
  @override
  Future<List<AttentionItem>> getAttention() async => <AttentionItem>[
        _item('overdue_invoices'),
        _item('overdue_invoices'), // duplicate id
        _item('unassigned_tasks'),
      ];

  static AttentionItem _item(String id) => AttentionItem(
        id: id,
        kind: id,
        severity: 'high',
        count: 1,
        titleEn: '',
        titleAr: '',
        bodyEn: '',
        bodyAr: '',
      );

  @override
  Future<List<AppNotification>> getNotifications() async => const <AppNotification>[];
  @override
  Future<void> markRead(String id) async {}
  @override
  Future<void> markAllRead() async {}
  @override
  Future<void> registerDevice() async {}
  @override
  Future<bool> requestPermission() async => false;
  @override
  Future<void> unregisterDevice() async {}
  @override
  Stream<void> get pushes => const Stream<void>.empty();
  @override
  Future<bool> isOsPermissionGranted() async => false;
}

void main() {
  test('getAttention de-dupes by id (no item twice)', () async {
    final NotificationsRepositoryImpl repo = NotificationsRepositoryImpl(_FakeDs(), _FakeRealtime());
    final result = await repo.getAttention();
    final List<AttentionItem> items = result.getOrElse((_) => <AttentionItem>[]);
    expect(items.map((AttentionItem i) => i.id), <String>['overdue_invoices', 'unassigned_tasks']);
  });
}
