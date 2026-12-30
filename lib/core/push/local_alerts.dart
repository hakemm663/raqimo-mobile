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

  /// The answer to a comment, written in the notification itself. iOS asks for
  /// the code of a locked phone first, then the app opens, sends it and says
  /// whether it is out.
  static const String replyAction = 'reply';
  static String _comment(bool ar) => 'comment_${ar ? 'ar' : 'en'}';
  static final List<DarwinNotificationCategory> categories = <DarwinNotificationCategory>[
    for (final (bool ar, String answer, String send) in const <(bool, String, String)>[
      (false, 'Answer', 'Send'),
      (true, 'رد', 'إرسال'),
    ])
      DarwinNotificationCategory(
        _comment(ar),
        actions: <DarwinNotificationAction>[
          DarwinNotificationAction.text(
            replyAction,
            answer,
            buttonTitle: send,
            options: <DarwinNotificationActionOption>{
              DarwinNotificationActionOption.authenticationRequired,
              DarwinNotificationActionOption.foreground,
            },
          ),
        ],
      ),
  ];

  /// What was written in the notification, or null for an ordinary tap.
  static String? replyOf(NotificationResponse? r) {
    final String text = r?.actionId == replyAction ? (r?.input ?? '').trim() : '';
    return text.isEmpty ? null : text;
  }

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
            // Comments can be answered here, and they stack on their own, apart from the results of posts.
            categoryIdentifier: n.type == 'social_comment' ? _comment(ar) : null,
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
