import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/live/notification_banner.dart';
import 'package:raqimo/core/push/local_alerts.dart';
import 'package:raqimo/core/push/notification_route.dart';

NotificationBanner _n(String id, {String type = 'payment_received'}) => NotificationBanner(
    id: id,
    type: type,
    titleEn: 'Paid',
    titleAr: 'دُفعت',
    bodyEn: 'EGP 500',
    bodyAr: '٥٠٠',
    route: 'invoices',
    invoiceId: 'i1',
    businessId: 'b1');

class _Plugin implements FlutterLocalNotificationsPlugin {
  final List<(int, String?, String?)> shown = <(int, String?, String?)>[];
  final List<(String?, String?)> kinds = <(String?, String?)>[];
  bool broken = false;
  @override
  Future<void> show(
      {required int id, String? title, String? body, NotificationDetails? notificationDetails, String? payload}) async {
    if (broken) throw PlatformException(code: 'x');
    shown.add((id, title, payload));
    kinds.add((notificationDetails?.iOS?.categoryIdentifier, notificationDetails?.iOS?.threadIdentifier));
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('news is shown by the phone in the language of the app, and its tap knows the page', () async {
    final _Plugin p = _Plugin();
    final LocalAlerts a = LocalAlerts(p, enabled: () async => true, arabic: () => true);
    expect(await a.show(_n('1')), isTrue);
    expect(p.shown.single.$2, 'دُفعت');
    final Map<String, String?> to = LocalAlerts.decode(p.shown.single.$3);
    expect(<String?>[to['id'], to['route'], to['invoiceId'], to['businessId'], to['entityId']],
        <String?>['1', 'invoices', 'i1', 'b1', null]);
    expect(LocalAlerts.decode('not json'), isEmpty);
    expect(LocalAlerts.decode(null), isEmpty);
  });

  test('answering and approving in a notification, only on an unlocked phone', () {
    for (final DarwinNotificationCategory c in LocalAlerts.categories) {
      expect(c.actions.single.options, contains(DarwinNotificationActionOption.authenticationRequired));
    }
    NotificationResponse answer(String? action, String? text) => NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotificationAction, actionId: action, input: text);
    expect(LocalAlerts.replyOf(answer(LocalAlerts.replyAction, ' Yes ')), 'Yes');
    expect(LocalAlerts.replyOf(answer(LocalAlerts.replyAction, '  ')), isNull);
    expect(LocalAlerts.replyOf(answer(null, 'Yes')), isNull);
    expect(LocalAlerts.replyOf(answer(LocalAlerts.approveAction, null)), approveExtra);
  });

  test('a chat can be answered and is a pile of its own; what waits can be approved', () async {
    final _Plugin p = _Plugin();
    final LocalAlerts a = LocalAlerts(p, enabled: () async => true, arabic: () => false);
    for (final (String type, String route, String? id, String? action) in <(String, String, String?, String?)>[
      ('social_message', 'social', 'c1', null),
      ('ai_needs_approval', 'approvals', 'k1', null),
      ('leave_requested', 'leave', 'l1', 'decide_leave'),
      ('leave_decided', 'leave', 'l1', null),
      ('payment_received', 'invoices', null, null),
    ]) {
      await a.show(NotificationBanner(
          id: '$type$route',
          type: type,
          titleEn: '',
          titleAr: '',
          bodyEn: '',
          bodyAr: '', //
          route: route,
          entityId: id,
          action: action));
    }
    expect(p.kinds, <(String?, String?)>[
      ('comment_en', 'chat-c1'), ('approve_en', 'approvals'), ('approve_en', 'leave'), (null, 'leave'), //
      (null, 'invoices'),
    ]);
  });

  test('not allowed or broken: the banner in the app takes over, once', () async {
    final _Plugin p = _Plugin();
    bool allowed = true;
    final NotificationBannerBus bus = NotificationBannerBus()
      ..showOnPhone = LocalAlerts(p, enabled: () async => allowed, arabic: () => false).show;
    final List<String> inApp = <String>[];
    bus.stream.listen((NotificationBanner b) => inApp.add(b.id));

    expect(bus.show(_n('1')), isTrue);
    expect(bus.show(_n('1')), isFalse);
    await pumpEventQueue();
    expect(p.shown, hasLength(1));
    expect(inApp, isEmpty);

    allowed = false;
    bus.show(_n('2'));
    await pumpEventQueue();
    allowed = p.broken = true;
    bus.show(_n('3'));
    await pumpEventQueue();
    expect(inApp, <String>['2', '3']);
  });

  test('a kind of news that is switched off stays quiet but still counts as new', () async {
    final NotificationBannerBus bus = NotificationBannerBus()..wants = (String t) => t != 'invoice_viewed';
    final List<String> inApp = <String>[];
    bus.stream.listen((NotificationBanner b) => inApp.add(b.id));
    expect(bus.show(_n('1', type: 'invoice_viewed')), isTrue);
    expect(bus.show(_n('2')), isTrue);
    await pumpEventQueue();
    expect(inApp, <String>['2']);
  });

  test('when iOS wakes the app it looks for news and answers', () async {
    int looked = 0;
    LocalAlerts(_Plugin(), enabled: () async => true, arabic: () => false).onWake(() async => looked++);
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
        'raqimo/alerts', const StandardMethodCodec().encodeMethodCall(const MethodCall('check')), (_) {});
    expect(looked, 1);
  });
}
