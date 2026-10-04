import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/auth/secure_session_storage.dart';
import 'core/config/supabase_config.dart';
import 'core/di/injection.dart';
import 'core/push/push_service.dart';
import 'core/settings/local_settings_store.dart';

Future<void> main() async {
  final WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  // Hold the native splash on screen until the initial session is resolved
  // (removed from app.dart once AuthCubit leaves AuthInitial) — no Dart
  // splash screen needed. See flutter_native_splash.yaml.
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Auth config is injected at build time — never hardcoded (see
  // SupabaseConfig / README "Setup"). Without it, show a clear message
  // instead of crashing on a bad initialize().
  if (!SupabaseConfig.isConfigured) {
    FlutterNativeSplash.remove();
    runApp(const _MissingSupabaseConfigApp());
    return;
  }

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
    // Store the JWT in the OS keychain / Android Keystore instead of the
    // default SharedPreferences (plain text). SecureSessionStorage implements
    // the supabase_flutter LocalStorage interface — see core/auth/.
    authOptions: const FlutterAuthClientOptions(
      localStorage: SecureSessionStorage(),
    ),
  );

  // Firebase is used for push notifications only (Cloud Messaging) —
  // the backend/Postgres remains the system of record. Non-fatal: until a
  // Firebase project exists (run `flutterfire configure`, then pass
  // `options: DefaultFirebaseOptions.currentPlatform` below — see
  // README.md "Push notifications"), the app should still run.
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint(
      'Firebase not configured yet — push notifications disabled. ($e)',
    );
  }

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  configureDependencies(prefs);

  // "Remember me" off → drop any session Supabase restored on this cold start,
  // so the user must sign in again. (main() runs only on a fresh process
  // launch, not on resume, so a same-run session is preserved.)
  if (!getIt<LocalSettingsStore>().rememberMe &&
      Supabase.instance.client.auth.currentSession != null) {
    await Supabase.instance.client.auth.signOut();
  }

  // Initialise OS push plumbing: Android channel, iOS foreground options,
  // background-message handler, foreground display, and tap → deep-link
  // routing. No-ops if Firebase is not configured, so the app is safe in CI
  // and on devices without google-services.json / GoogleService-Info.plist.
  //
  // Fire-and-forget: push setup must NEVER gate app startup. On the iOS
  // Simulator (no APNs) FCM readiness calls can stall indefinitely; awaiting
  // them here would hold the native splash forever. The handlers register
  // synchronously; only the cold-start lookup is deferred.
  unawaited(getIt<PushService>().init());

  runApp(const RaqimoApp());
}

class _MissingSupabaseConfigApp extends StatelessWidget {
  const _MissingSupabaseConfigApp();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Supabase is not configured. Run the app with '
              '--dart-define=SUPABASE_URL=... and '
              '--dart-define=SUPABASE_PUBLISHABLE_KEY=...',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
