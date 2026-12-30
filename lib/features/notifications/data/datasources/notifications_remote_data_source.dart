import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../../../../core/push/notification_route.dart';
import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/attention_item.dart';
import 'push_registration.dart';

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
  NotificationsRemoteDataSourceImpl(this._client, this._push, {required bool Function() pushWanted})
      : _pushWanted = pushWanted;
  final BackendApiClient _client;
  final PushRegistration _push;

  /// The switch in Settings.
  final bool Function() _pushWanted;
  StreamSubscription<String>? _ids;
  String? _id;

  /// Signing out and in again quickly must not end up signed off.
  Future<void> _last = Future<void>.value();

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
        route: notificationPage(d),
        invoiceId: d['invoice_id'] as String?,
        invoiceNumber: d['invoice_number'] as String?,
        entityId: notificationEntityId(d),
        action: notificationAction(d),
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

  @override
  Future<void> registerDevice() async {
    if (!_push.available || !_pushWanted()) return;
    // Register silently only when permission is already granted — never prompt.
    if (!await isOsPermissionGranted()) return;
    await _inTurn(_register);
  }

  @override
  Future<bool> requestPermission() async {
    if (!_push.available) return false;
    final bool granted = await _push.ask();
    if (granted) await _inTurn(_register);
    return granted;
  }

  /// Firebase answers on the stream, so listen before asking. Every answer is
  /// sent, also the same one again: the server forgets phones it has not seen.
  Future<void> _register() async {
    _ids ??= _push.ids.listen((String id) => unawaited(_save(id)));
    await _push.register();
  }

  Future<void> _save(String id) async {
    _id = id;
    try {
      await _client.post('/notifications/token', body: <String, dynamic>{
        'fcmToken': id,
        'kind': 'fid',
        'platform': _push.platform,
      });
    } on Exception {
      // It is sent again when the app comes back to the front.
    }
  }

  /// Off at the server and off at Firebase. The second is enough on its own
  /// when the session has already ended or the line is down.
  @override
  Future<void> unregisterDevice() async {
    if (!_push.available) return;
    await _inTurn(() async {
      final String? id = _id;
      _id = null;
      await _ids?.cancel();
      _ids = null;
      try {
        if (id != null) await _client.delete('/notifications/token', body: <String, dynamic>{'fcmToken': id});
      } finally {
        await _push.unregister();
      }
    });
  }

  Future<void> _inTurn(Future<void> Function() step) {
    final Future<void> run = _last.then((_) => step());
    _last = run.then((_) {}, onError: (_) {});
    return run;
  }

  @override
  Stream<void> get pushes => _push.available ? FirebaseMessaging.onMessage.map((_) {}) : const Stream<void>.empty();

  @override
  Future<bool> isOsPermissionGranted() async {
    if (!_push.available) return false;
    try {
      return await _push.isAllowed();
    } catch (_) {
      return false;
    }
  }
}
