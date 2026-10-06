import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import '../di/injection.dart';
import '../../features/notifications/presentation/cubit/notifications_cubit.dart';

// ---------------------------------------------------------------------------
// Top-level background handler — MUST be a top-level function (not a method)
// and MUST be annotated with @pragma('vm:entry-point') so the AOT compiler
// keeps it reachable from the FCM background isolate.
//
// DI is NOT available in this isolate; only Firebase APIs are safe to call.
// Notification-message payloads from the backend are FCM notification messages,
// so the system displays them automatically. Data-only messages would need
// local-notification display here — that is out of scope for Wave 1.
// ---------------------------------------------------------------------------
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ensure Firebase is initialised in the background isolate.
  await Firebase.initializeApp();
  // Background inbox refresh is deferred until the app foregrounds
  // (NotificationsCubit.start() re-fetches on next app lifecycle resume).
}

// ---------------------------------------------------------------------------
// Constants — shared between the channel declaration and show() calls so
// Android always resolves the same channel.
// ---------------------------------------------------------------------------
const String _kChannelId = 'raqimo_main';
const String _kChannelName = 'Raqimo Alerts';
const String _kChannelDescription =
    'Invoice views, payments received and account alerts.';

// Monochrome white notification icon name (without prefix).
// QA must create res/drawable/ic_stat_raqimo.xml (white vector, 24 dp) in
// android/app/src/main/res/drawable/. Until the asset exists, Android falls
// back to the launcher icon — the notification still appears but may look
// slightly off on dark status bars.
// See native QA to-do list at the bottom of docs/BACKEND_REQUESTS.md.
const String _kSmallIcon = 'ic_stat_raqimo';

/// Wraps all OS push-notification plumbing for Raqimo:
///
/// - Android high-importance channel  (heads-up + lock-screen + sound)
/// - iOS foreground presentation      (alert + badge + sound while app is open)
/// - Foreground message display       via flutter_local_notifications
/// - Tap → deep-link routing          via go_router
/// - Cold-start routing               via [FirebaseMessaging.getInitialMessage]
///
/// Call [init] once from [main] **after** [Firebase.initializeApp] and
/// [configureDependencies]. The method is a no-op when Firebase is not
/// configured (missing google-services.json / GoogleService-Info.plist), so
/// the app continues to work in CI and on devices without a Firebase project.
class PushService {
  PushService({required GlobalKey<NavigatorState> navigatorKey})
      : _navigatorKey = navigatorKey;

  final GlobalKey<NavigatorState> _navigatorKey;

  // Singleton-safe: FlutterLocalNotificationsPlugin uses a factory constructor
  // that returns the same instance every time.
  final FlutterLocalNotificationsPlugin _localPlugin =
      FlutterLocalNotificationsPlugin();

  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  // -------------------------------------------------------------------------
  // Public API
  // -------------------------------------------------------------------------

  Future<void> init() async {
    if (!_firebaseReady) return;

    await _initLocalNotifications();

    // iOS: show alert/badge/sound while the app is in the foreground.
    // Without this, FCM silently drops notification messages on iOS when the
    // app is open.
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Register the top-level background handler (must be a top-level fn).
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Foreground → display a local heads-up notification.
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Background → foreground tap (app was suspended, user tapped a banner).
    FirebaseMessaging.onMessageOpenedApp.listen(_handleTap);

    // Cold-start tap (app was terminated, user tapped a notification that
    // relaunched it). Defer routing until the widget tree is ready.
    // Timeout guards the iOS Simulator (no APNs), where this call can otherwise
    // never complete; null just means "not launched from a notification".
    final RemoteMessage? initial = await FirebaseMessaging.instance
        .getInitialMessage()
        .timeout(const Duration(seconds: 5), onTimeout: () => null);
    if (initial != null) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _handleTap(initial));
    }
  }

  /// Shows a representative Raqimo notification via flutter_local_notifications.
  ///
  /// **Debug only** — this method is a no-op in release builds ([kDebugMode]
  /// is false after `flutter build`).
  ///
  /// UX / QA can wire this to a hidden debug button or invoke it from the
  /// Dart DevTools / Flutter console:
  ///   `getIt<PushService>().showTestNotification()`
  ///
  /// Tapping the notification routes to `/invoice/<invoiceId>` through the
  /// same tap handler as a real FCM message.
  Future<void> showTestNotification({
    String invoiceId = 'test-invoice-001',
    String title = 'Invoice #INV-042 opened',
    String body = 'Your customer just viewed your invoice.',
  }) async {
    if (!kDebugMode) return;
    await _showLocalNotification(
      id: 9999,
      title: title,
      body: body,
      invoiceId: invoiceId,
    );
  }

  // -------------------------------------------------------------------------
  // Routing helpers — pure logic, testable without Flutter framework
  // -------------------------------------------------------------------------

  /// Returns the go_router path for a notification payload.
  ///
  /// Exported as a static so unit tests can verify routing rules without
  /// spinning up the widget tree.
  static String routeForPayload({String? invoiceId}) {
    if (invoiceId != null && invoiceId.isNotEmpty) {
      return '/invoice/$invoiceId';
    }
    return '/notifications';
  }

  // -------------------------------------------------------------------------
  // Private helpers
  // -------------------------------------------------------------------------

  Future<void> _initLocalNotifications() async {
    // Android: @mipmap/ic_launcher is the default fallback icon.
    // The production small-icon is @drawable/ic_stat_raqimo — QA provides the
    // monochrome white vector asset (see native to-do list).
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS / macOS: permission is handled by FCM inside registerDevice() in
    // NotificationsRemoteDataSource — do not prompt again here.
    const DarwinInitializationSettings darwinInit =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    // v22+ uses named parameter 'settings:' (not positional).
    await _localPlugin.initialize(
      settings: const InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      ),
      onDidReceiveNotificationResponse: _onLocalNotificationTap,
    );

    // Create the Android high-importance channel once at startup.
    // High importance = heads-up banners + lock-screen + sound.
    // Android silently ignores a duplicate createNotificationChannel call
    // (the channel is immutable after first creation), so this is safe every
    // cold start.
    await _localPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _kChannelId,
            _kChannelName,
            description: _kChannelDescription,
            importance: Importance.high,
            enableVibration: true,
            playSound: true,
          ),
        );

    // Android 13+ (API 33) REQUIRES an explicit runtime POST_NOTIFICATIONS
    // grant or the OS silently drops every notification — this is the usual
    // reason a correctly-configured app shows nothing in the tray. Prompt here
    // (no-op/returns true on older Android). FirebaseMessaging.requestPermission
    // alone does not reliably trigger this dialog on Android.
    await _localPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final RemoteNotification? notification = message.notification;
    if (notification == null) return;
    final String? invoiceId = message.data['invoice_id'] as String?;
    _showLocalNotification(
      // Stable ID from messageId avoids stacking duplicate heads-up banners
      // for the same FCM message.
      id: (message.messageId ?? notification.title ?? '').hashCode,
      title: notification.title ?? '',
      body: notification.body ?? '',
      invoiceId: invoiceId,
    );
    // Refresh the in-app inbox so the badge + notification list update live
    // without the user needing to open the Notifications page.
    // getIt<NotificationsCubit>() is safe here — NotificationsCubit is
    // registered as a lazySingleton, so this returns the app-wide instance.
    if (getIt.isRegistered<NotificationsCubit>()) {
      getIt<NotificationsCubit>().refresh();
    }
  }

  Future<void> _showLocalNotification({
    required int id,
    required String title,
    required String body,
    String? invoiceId,
  }) {
    // v22+ uses named parameters for show().
    return _localPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _kChannelId,
          _kChannelName,
          channelDescription: _kChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
          // Monochrome white status-bar icon (system tints it).
          icon: _kSmallIcon,
          // Full-colour Raqimo logo shown on the right of the notification so
          // it reads as a branded Raqimo alert, not a generic one.
          largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      // Encode the invoiceId as payload so _onLocalNotificationTap can route.
      payload: invoiceId,
    );
  }

  /// Called when the user taps a notification shown by flutter_local_notifications
  /// (i.e. a foreground FCM message we displayed locally).
  void _onLocalNotificationTap(NotificationResponse response) {
    _navigateTo(invoiceId: response.payload);
  }

  /// Called when the user taps an FCM system notification (app was backgrounded).
  void _handleTap(RemoteMessage message) {
    final String? invoiceId = message.data['invoice_id'] as String?;
    _navigateTo(invoiceId: invoiceId);
  }

  void _navigateTo({String? invoiceId}) {
    final BuildContext? ctx = _navigatorKey.currentContext;
    if (ctx == null) return;
    final String route = routeForPayload(invoiceId: invoiceId);
    // push() preserves the current route stack (e.g. /home), so Back works
    // naturally after viewing the notification target.
    GoRouter.of(ctx).push(route);
  }
}
