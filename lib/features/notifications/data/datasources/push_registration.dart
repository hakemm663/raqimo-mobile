import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// This phone's place at Firebase. The installation ID never comes back from
/// [register]; it arrives on [ids], also when Firebase changes it later.
abstract interface class PushRegistration {
  /// Push works only when the build carries a Firebase config
  /// (google-services.json / GoogleService-Info.plist).
  bool get available;
  String get platform;
  Stream<String> get ids;
  Future<bool> isAllowed();
  Future<bool> ask();
  Future<void> register();
  Future<void> unregister();
}

class FirebasePushRegistration implements PushRegistration {
  const FirebasePushRegistration();

  FirebaseMessaging get _fm => FirebaseMessaging.instance;

  @override
  bool get available => Firebase.apps.isNotEmpty;

  @override
  String get platform => Platform.isIOS ? 'ios' : 'android';

  @override
  Stream<String> get ids => _fm.onRegistered;

  @override
  Future<bool> isAllowed() async => _granted(await _fm.getNotificationSettings());

  @override
  Future<bool> ask() async => _granted(await _fm.requestPermission());

  @override
  Future<void> register() async {
    if (Platform.isIOS) {
      // An iPhone app signed without Apple's push service cannot register.
      // When Apple only answers later, Firebase registers on its own.
      if (await _fm.getAPNSToken() == null) return;
    } else {
      await _fm.setAutoInitEnabled(true);
    }
    await _fm.register();
  }

  @override
  Future<void> unregister() async {
    // Otherwise Firebase registers again at the next start, signed in or not.
    // On an iPhone this would also switch off Apple's own registration.
    if (!Platform.isIOS) await _fm.setAutoInitEnabled(false);
    await _fm.unregister();
  }

  bool _granted(NotificationSettings s) =>
      s.authorizationStatus == AuthorizationStatus.authorized ||
      s.authorizationStatus == AuthorizationStatus.provisional;
}
