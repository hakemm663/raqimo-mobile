import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../../../core/push/notification_route.dart';
import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/attention_item.dart';

abstract interface class NotificationsRemoteDataSource {
  Future<List<AppNotification>> getNotifications();

  /// Manager "needs attention" list (GET /notifications/attention), urgent
  /// first. Backs the home "Today" action list.
  Future<List<AttentionItem>> getAttention();
  Future<void> markRead(String id);
  Future<void> markAllRead();

  /// Registers this device's token with the backend — but ONLY if the OS has
  /// already granted notification permission. Never prompts (so a silent
  /// background register on every start can't surprise the user with a system
  /// dialog). Use [requestPermission] to ask.
  Future<void> registerDevice();

  /// Prompts for OS notification permission (the one explicit ask, from the
  /// after-sign-in sheet). Registers the token when granted. Returns whether
  /// permission is now granted.
  Future<bool> requestPermission();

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
        route: d['route'] as String?,
        invoiceId: d['invoice_id'] as String?,
        invoiceNumber: d['invoice_number'] as String?,
        entityId: notificationEntityId(d),
        action: d['action'] as String?,
      );
    }).toList(growable: false);
  }

  @override
  Future<List<AttentionItem>> getAttention() async {
    final dynamic data = await _client.get('/notifications/attention');
    return unwrapList(data).map((dynamic e) {
      final Map<String, dynamic> m = (e as Map).cast<String, dynamic>();
      final String titleEn = (m['title'] ?? m['titleEn'] ?? '') as String;
      final String bodyEn = (m['body'] ?? m['bodyEn'] ?? '') as String;
      return AttentionItem(
        id: (m['id'] ?? '${m['kind']}') as String,
        kind: (m['kind'] ?? '') as String,
        severity: (m['severity'] ?? 'low') as String,
        count: (m['count'] as num?)?.toInt() ?? 0,
        titleEn: titleEn,
        titleAr: (m['titleAr'] ?? titleEn) as String,
        bodyEn: bodyEn,
        bodyAr: (m['bodyAr'] ?? bodyEn) as String,
        route: m['route'] as String?,
        params: (m['params'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{},
        createdAt: DateTime.tryParse(m['createdAt'] as String? ?? '')?.toLocal(),
      );
    }).toList(growable: false);
  }

  @override
  Future<void> markRead(String id) async => _client.patch('/notifications/$id/read');

  @override
  Future<void> markAllRead() async => _client.patch('/notifications/read-all');

  bool _refreshHooked = false;

  @override
  Future<void> registerDevice() async {
    if (!_pushAvailable) return;
    // Register silently only when permission is already granted — never prompt.
    if (!await isOsPermissionGranted()) return;
    await _sendToken();
  }

  @override
  Future<bool> requestPermission() async {
    if (!_pushAvailable) return false;
    final NotificationSettings s = await FirebaseMessaging.instance.requestPermission();
    final bool granted = s.authorizationStatus == AuthorizationStatus.authorized ||
        s.authorizationStatus == AuthorizationStatus.provisional;
    if (granted) await _sendToken();
    return granted;
  }

  /// Fetches the FCM token and posts it, and (once) keeps it fresh on rotation.
  Future<void> _sendToken() async {
    final FirebaseMessaging fm = FirebaseMessaging.instance;
    // An iPhone app signed without Apple's push service has no token to give.
    if (!await _hasToken(fm)) return;
    // The backend sends to tokens. register() gives an installation ID instead,
    // so it has to change there first (docs/BACKEND_REQUESTS.md).
    // ignore: deprecated_member_use
    final String? token = await fm.getToken();
    if (token == null) return;
    _token = token;
    await _client.post('/notifications/token', body: {
      'fcmToken': token,
      'platform': Platform.isIOS ? 'ios' : 'android',
    });
    if (!_refreshHooked) {
      _refreshHooked = true;
      // ignore: deprecated_member_use
      fm.onTokenRefresh.listen((String t) {
        _token = t;
        _client.post('/notifications/token', body: {
          'fcmToken': t,
          'platform': Platform.isIOS ? 'ios' : 'android',
        });
      });
    }
  }

  Future<bool> _hasToken(FirebaseMessaging fm) async => !Platform.isIOS || await fm.getAPNSToken() != null;

  @override
  Future<void> unregisterDevice() async {
    if (!_pushAvailable || !await _hasToken(FirebaseMessaging.instance)) return;
    // ignore: deprecated_member_use
    final String? token = _token ?? await FirebaseMessaging.instance.getToken();
    if (token == null) return;
    await _client.delete('/notifications/token', body: {'fcmToken': token});
  }

  @override
  Stream<void> get pushes => _pushAvailable ? FirebaseMessaging.onMessage.map((_) {}) : const Stream<void>.empty();

  @override
  Future<bool> isOsPermissionGranted() async {
    if (!_pushAvailable) return false;
    try {
      final NotificationSettings s = await FirebaseMessaging.instance.getNotificationSettings();
      return s.authorizationStatus == AuthorizationStatus.authorized ||
          s.authorizationStatus == AuthorizationStatus.provisional;
    } catch (_) {
      return false;
    }
  }
}
