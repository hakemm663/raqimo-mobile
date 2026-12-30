import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../live/notification_banner.dart';

/// iPhone notifications without Apple's push service.
///
/// Push to an iPhone needs a paid Apple Developer account. Until then the
/// phone makes the notification itself from the live connection: while Raqimo is
/// open, for the short time iOS lets it run after the person leaves, and when
/// iOS wakes it in the background to look for news. A closed app gets nothing.
class LocalAlerts {
  LocalAlerts(this._plugin, {required this.enabled, required this.arabic, MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('raqimo/alerts');

  final FlutterLocalNotificationsPlugin _plugin;
  final MethodChannel _channel;

  /// The person allows notifications, and real push does not deliver them.
  final Future<bool> Function() enabled;
  final bool Function() arabic;

  /// iOS woke the app: [check] looks for news before it sleeps again.
  void onWake(Future<void> Function() check) => _channel.setMethodCallHandler((MethodCall call) async {
        if (call.method == 'check') await check();
      });

  /// False when it was not shown, so the banner inside the app can take over.
  Future<bool> show(NotificationBanner n) async {
    try {
      if (!await enabled()) return false;
      final bool ar = arabic();
      await _plugin.show(
        // The same news twice replaces itself.
        id: n.id.hashCode & 0x7fffffff,
        title: ar ? n.titleAr : n.titleEn,
        body: ar ? n.bodyAr : n.bodyEn,
        notificationDetails: NotificationDetails(
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBanner: true,
            presentList: true,
            presentSound: true,
            // Comments stack on their own, apart from the results of posts.
            threadIdentifier: n.type == 'social_comment' ? n.type : n.route,
          ),
        ),
        payload: encode(n),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  static String encode(NotificationBanner n) => jsonEncode(<String, String?>{
        'id': n.id,
        'route': n.route,
        'invoiceId': n.invoiceId,
        'entityId': n.entityId,
        'action': n.action,
        'businessId': n.businessId,
      });

  /// What a tapped notification points at; empty when it says nothing.
  static Map<String, String?> decode(String? payload) {
    try {
      final Object? m = payload == null ? null : jsonDecode(payload);
      return m is Map
          ? m.map((Object? k, Object? v) => MapEntry<String, String?>('$k', v?.toString()))
          : const <String, String?>{};
    } on FormatException {
      return const <String, String?>{};
    }
  }
}
