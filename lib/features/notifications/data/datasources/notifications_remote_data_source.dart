import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/app_notification.dart';

abstract interface class NotificationsRemoteDataSource {
  Future<List<AppNotification>> getNotifications();
  Future<void> markRead(String id);
  Future<void> markAllRead();
  Future<void> registerDevice();
  Future<void> unregisterDevice();
  Stream<void> get pushes;
  Future<bool> isOsPermissionGranted();
}

class NotificationsRemoteDataSourceImpl implements NotificationsRemoteDataSource {
  NotificationsRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;
  String? _token;

  /// Push works only when the build carries a Firebase config
  /// (google-services.json / GoogleService-Info.plist).
  bool get _pushAvailable => Firebase.apps.isNotEmpty;

  @override
  Future<List<AppNotification>> getNotifications() async {
    final dynamic data = await _client.get('/notifications');
    return unwrapList(data).map((dynamic e) {
      final Map<String, dynamic> m = (e as Map).cast<String, dynamic>();
      final Map<String, dynamic> d = (m['data'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
      return AppNotification(
        id: m['id'] as String,
        type: (m['type'] ?? d['type'] ?? '') as String,
        titleEn: (m['title_en'] ?? m['title'] ?? '') as String,
        titleAr: (m['title_ar'] ?? m['title_en'] ?? '') as String,
        bodyEn: (m['body_en'] ?? m['body'] ?? '') as String,
        bodyAr: (m['body_ar'] ?? m['body_en'] ?? '') as String,
        createdAt: DateTime.tryParse(m['created_at'] as String? ?? '')?.toLocal() ?? DateTime.now(),
        readAt: DateTime.tryParse(m['read_at'] as String? ?? '')?.toLocal(),
        invoiceId: d['invoice_id'] as String?,
        invoiceNumber: d['invoice_number'] as String?,
      );
    }).toList(growable: false);
  }

  @override
  Future<void> markRead(String id) async => _client.patch('/notifications/$id/read');

  @override
  Future<void> markAllRead() async => _client.patch('/notifications/read-all');

  @override
  Future<void> registerDevice() async {
    if (!_pushAvailable) return;
    final FirebaseMessaging fm = FirebaseMessaging.instance;
    final NotificationSettings s = await fm.requestPermission();
    if (s.authorizationStatus == AuthorizationStatus.denied) return;
    final String? token = await fm.getToken();
    if (token == null) return;
    _token = token;
    await _client.post('/notifications/token', body: {
      'fcmToken': token,
      'platform': Platform.isIOS ? 'ios' : 'android',
    });
    fm.onTokenRefresh.listen((String t) {
      _token = t;
      _client.post('/notifications/token', body: {'fcmToken': t, 'platform': Platform.isIOS ? 'ios' : 'android'});
    });
  }

  @override
  Future<void> unregisterDevice() async {
    if (!_pushAvailable) return;
    final String? token = _token ?? await FirebaseMessaging.instance.getToken();
    if (token == null) return;
    await _client.delete('/notifications/token', body: {'fcmToken': token});
  }

  @override
  Stream<void> get pushes =>
      _pushAvailable ? FirebaseMessaging.onMessage.map((_) {}) : const Stream<void>.empty();

  @override
  Future<bool> isOsPermissionGranted() async {
    if (!_pushAvailable) return false;
    try {
      final NotificationSettings s =
          await FirebaseMessaging.instance.getNotificationSettings();
      return s.authorizationStatus == AuthorizationStatus.authorized ||
          s.authorizationStatus == AuthorizationStatus.provisional;
    } catch (_) {
      return false;
    }
  }
}
