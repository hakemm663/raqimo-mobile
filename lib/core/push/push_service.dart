import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import '../business/business_context.dart';
import '../di/injection.dart';
import '../live/live_bus.dart';
import '../live/notification_banner.dart';
import '../../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../settings/local_settings_store.dart';
import '../../features/notifications/domain/entities/app_notification.dart';
import 'local_alerts.dart';
import 'notification_route.dart';

// ---------------------------------------------------------------------------
// Top-level background handler — MUST be a top-level function (not a method)
// and MUST be annotated with @pragma('vm:entry-point') so the AOT compiler
// keeps it reachable from the FCM background isolate.
//
// DI is NOT available in this isolate; only Firebase APIs are safe to call.
// Notification-message payloads from the backend are FCM notification messages,
// so the system displays them automatically (via the manifest's default
// channel raqimo_main). The in-app inbox re-fetches when the app next resumes.
// ---------------------------------------------------------------------------
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

// Shared between the channel declaration and the manifest default so Android
// always resolves the same high-importance channel.
const String _kChannelId = 'raqimo_main';
const String _kChannelName = 'Raqimo Alerts';
const String _kChannelDescription = 'Invoice views, payments received and account alerts.';

/// Wraps all OS push-notification plumbing for Raqimo:
///
/// - Android high-importance channel  (heads-up + lock-screen + sound)
/// - Foreground messages              shown as the in-app Raqimo banner (the
///   system banner is suppressed so the two never both appear)
/// - Tap → deep-link routing          by `route` + ids + role, marking the row
///   read; Back returns to Home
/// - Cold-start routing               via [FirebaseMessaging.getInitialMessage]
///
/// Permission is NOT requested here — it is asked once, after sign-in, through
/// a small RqSheet (see askPushPermissionOnce). Call [init] once from [main]
/// after [Firebase.initializeApp] and [configureDependencies]; it is a no-op
/// when Firebase is not configured.
class PushService {
  PushService({
    required GlobalKey<NavigatorState> navigatorKey,
    required BusinessContextCubit businessContext,
    required NotificationBannerBus bannerBus,
    required LiveBus liveBus,
  })  : _navigatorKey = navigatorKey,
        _businessContext = businessContext,
        _bannerBus = bannerBus,
        _liveBus = liveBus;

  final BusinessContextCubit _businessContext;
  final NotificationBannerBus _bannerBus;
  final LiveBus _liveBus;
  final GlobalKey<NavigatorState> _navigatorKey;

  final FlutterLocalNotificationsPlugin _localPlugin = FlutterLocalNotificationsPlugin();

  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  /// The phone makes the notifications itself: an iPhone app signed without
  /// Apple's push service. See [LocalAlerts].
  bool get alertsAreLocal => _local != null;
  LocalAlerts? _local;

  // -------------------------------------------------------------------------
  // Public API
  // -------------------------------------------------------------------------

  Future<void> init() async {
    if (!_firebaseReady) return;

    await _ensureAndroidChannel();
    final LocalSettingsStore settings = getIt<LocalSettingsStore>();
    _bannerBus.wants = settings.getNotificationTypeEnabled;
    if (defaultTargetPlatform == TargetPlatform.iOS && !await _hasApplePush()) await _startLocalAlerts(settings);

    // We show our own Raqimo banner while the app is open, so suppress the
    // iOS system foreground presentation entirely.
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: false,
      sound: false,
    );

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleTap);

    final RemoteMessage? initial =
        await FirebaseMessaging.instance.getInitialMessage().timeout(const Duration(seconds: 5), onTimeout: () => null);
    if (initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _handleTap(initial));
    }
  }

  /// Opens the record a notification points at: switches business first when
  /// it belongs to another business of this user, marks it read, and routes by
  /// `route` + ids + the signed-in role. Back returns to Home.
  ///
  /// [reply] is an answer written in the notification. It never travels in the
  /// path: a link from outside must not be able to answer in public.
  ///
  /// Shared by the push/banner taps and the inbox-row tap so behaviour is
  /// identical in every app state (foreground, background, cold start).
  Future<void> openNotification({
    String? route,
    String? invoiceId,
    String? entityId,
    String? action,
    String? notificationId,
    String? businessId,
    String? reply,
  }) async {
    // Cold-start tap arrives before the business is resolved: wait for the
    // gate, and drop the tap if the user turns out to be signed out.
    if (_businessContext.state is! BusinessContextLoaded) {
      final BusinessContextState next = await _businessContext.stream.firstWhere(
        (BusinessContextState s) => s is BusinessContextLoaded || s is BusinessContextInitial,
        orElse: () => const BusinessContextInitial(),
      );
      if (next is! BusinessContextLoaded) return;
      await WidgetsBinding.instance.endOfFrame;
    }

    final BusinessContextState bstate = _businessContext.state;
    if (bstate is! BusinessContextLoaded) return;

    // Business the notification belongs to.
    bool otherUnknownBusiness = false;
    if (businessId != null && businessId.isNotEmpty && businessId != bstate.businessId) {
      BusinessSummary? target;
      for (final BusinessSummary b in bstate.allBusinesses) {
        if (b.id == businessId) {
          target = b;
          break;
        }
      }
      if (target != null) {
        await _businessContext.switchTo(target);
        await WidgetsBinding.instance.endOfFrame;
      } else {
        // Not one of this user's businesses — don't leak it; open the inbox.
        otherUnknownBusiness = true;
      }
    }

    // Mark read in the app-wide inbox (and the backend) if we know the id.
    if (notificationId != null && notificationId.isNotEmpty && getIt.isRegistered<NotificationsCubit>()) {
      unawaited(getIt<NotificationsCubit>().markRead(notificationId));
    }

    final BuildContext? ctx = _navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;

    final String path = otherUnknownBusiness
        ? '/notifications'
        : notificationRoute(
            route: route,
            invoiceId: invoiceId,
            entityId: entityId,
            action: action,
            isManager: currentUserIsManager,
          );

    final GoRouter router = GoRouter.of(ctx);
    if (path == '/home') {
      router.go('/home');
      return;
    }
    // Reset to Home, then open the record on top, so Back always returns Home.
    router.go('/home');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? c = _navigatorKey.currentContext;
      if (c != null && c.mounted) unawaited(GoRouter.of(c).push(path, extra: reply));
    });
  }

  // -------------------------------------------------------------------------
  // Private helpers
  // -------------------------------------------------------------------------

  /// Apple answers a moment after the start, so it gets three seconds.
  Future<bool> _hasApplePush() async {
    for (int i = 0; i < 6; i++) {
      if (await FirebaseMessaging.instance.getAPNSToken() != null) return true;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    return false;
  }

  Future<void> _startLocalAlerts(LocalSettingsStore settings) async {
    final LocalAlerts local = LocalAlerts(
      _localPlugin,
      arabic: () {
        final BuildContext? c = _navigatorKey.currentContext;
        return c != null && Localizations.localeOf(c).languageCode == 'ar';
      },
      enabled: () async =>
          settings.notificationsEnabled &&
          (await FirebaseMessaging.instance.getNotificationSettings()).authorizationStatus ==
              AuthorizationStatus.authorized,
    );
    _local = local;
    _bannerBus.showOnPhone = local.show;
    local.onWake(_checkForNews);
    // The app was started by a tap on one of them.
    final NotificationAppLaunchDetails? start = await _localPlugin.getNotificationAppLaunchDetails();
    if (start?.didNotificationLaunchApp ?? false) _openLocal(start!.notificationResponse);
  }

  Future<void> _checkForNews() async {
    if (!getIt.isRegistered<NotificationsCubit>()) return;
    for (final AppNotification n in await getIt<NotificationsCubit>().loadNew()) {
      _bannerBus.show(NotificationBanner(
        id: n.id,
        type: n.type,
        titleEn: n.titleEn,
        titleAr: n.titleAr,
        bodyEn: n.bodyEn,
        bodyAr: n.bodyAr,
        route: n.route,
        invoiceId: n.invoiceId,
        entityId: n.entityId,
        action: n.action,
        businessId: _businessContext.businessId,
      ));
    }
  }

  void _openLocal(NotificationResponse? r) {
    final Map<String, String?> to = LocalAlerts.decode(r?.payload);
    if (to.isEmpty) return;
    unawaited(openNotification(
      route: to['route'],
      invoiceId: to['invoiceId'],
      entityId: to['entityId'],
      action: to['action'],
      notificationId: to['id'],
      businessId: to['businessId'],
      reply: LocalAlerts.replyOf(r),
    ));
  }

  Future<void> _ensureAndroidChannel() async {
    const AndroidInitializationSettings androidInit = AndroidInitializationSettings('ic_stat_raqimo');
    final DarwinInitializationSettings darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      notificationCategories: LocalAlerts.categories,
    );
    await _localPlugin.initialize(
      settings: InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      ),
      onDidReceiveNotificationResponse: _openLocal,
    );
    // High-importance channel so background/terminated notification messages
    // (delivered by the system on this channel) pop up with sound. Creating it
    // twice is a no-op. Permission is requested separately, after sign-in.
    final AndroidFlutterLocalNotificationsPlugin? android =
        _localPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    // One for each kind, so a person can silence one of them. The server names
    // the channel; what names none comes through the first.
    final bool ar = WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'ar';
    for (final (String id, String name, String about) in <(String, String, String)>[
      (_kChannelId, ar ? 'تنبيهات رقيمو' : _kChannelName, ar ? 'الفواتير والمدفوعات وحسابك.' : _kChannelDescription),
      ('raqimo_messages', ar ? 'الرسائل' : 'Messages', ar ? 'رسائل العملاء.' : 'Messages from customers.'),
      (
        'raqimo_comments',
        ar ? 'التعليقات' : 'Comments',
        ar ? 'تعليقات جديدة على منشوراتك.' : 'New comments on your Facebook and Instagram posts.'
      ),
      (
        'raqimo_approvals',
        ar ? 'بانتظارك' : 'Waiting for you',
        ar ? 'ما يحتاج موافقتك.' : 'What needs your yes or no.'
      ),
    ]) {
      await android?.createNotificationChannel(AndroidNotificationChannel(
        id,
        name,
        description: about,
        importance: Importance.high,
        enableVibration: true,
        playSound: true,
      ));
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final Map<String, dynamic> data = message.data;
    final String id = (data['notification_id'] ?? message.messageId ?? '').toString();
    final RemoteNotification? n = message.notification;
    // Show the Raqimo in-app banner instead of the system one. The banner bus
    // dedupes by id, so a Realtime row for the same event won't double up.
    final String? route = notificationPage(data);
    final String? businessId = data['business_id']?.toString();
    final bool isNew = _bannerBus.show(NotificationBanner(
      id: id.isEmpty ? UniqueKey().toString() : id,
      type: (data['type'] ?? '').toString(),
      titleEn: n?.title ?? '',
      titleAr: n?.title ?? '',
      bodyEn: n?.body ?? '',
      bodyAr: n?.body ?? '',
      route: route,
      invoiceId: data['invoice_id']?.toString(),
      entityId: notificationEntityId(data),
      action: notificationAction(data),
      businessId: businessId,
    ));
    if (isNew && route != null && (businessId == null || businessId == _businessContext.businessId)) {
      _liveBus.publish(route, <String>[id]);
    }
    if (getIt.isRegistered<NotificationsCubit>()) {
      getIt<NotificationsCubit>().refresh();
    }
  }

  void _handleTap(RemoteMessage message) {
    final Map<String, dynamic> data = message.data;
    openNotification(
      route: notificationPage(data),
      invoiceId: data['invoice_id']?.toString(),
      entityId: notificationEntityId(data),
      action: notificationAction(data),
      notificationId: data['notification_id']?.toString(),
      businessId: data['business_id']?.toString(),
    );
  }
}
