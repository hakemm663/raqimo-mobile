import 'dart:async';
// ignore: unnecessary_import
import 'dart:ui' show PlatformDispatcher;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'core/auth/secure_session_storage.dart';
import 'core/config/supabase_config.dart';
import 'core/diagnostics/startup_trace.dart';
import 'core/di/injection.dart';
import 'core/push/push_service.dart';
import 'core/settings/local_settings_store.dart';
import 'core/ui/rq_glass.dart';

Future<void> main() async {
  StartupTrace.markProcessStart();
  // The phone's log can be read with a cable: a store build writes nothing there.
  if (kReleaseMode) debugPrint = (String? message, {int? wrapWidth}) {};
  final WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  // Preserve the native splash until the initial session is resolved.
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  if (!SupabaseConfig.isConfigured) {
    FlutterNativeSplash.remove();
    runApp(const _MissingSupabaseConfigApp());
    return;
  }

  // Side by side: none needs another, and every start waits for the slowest.
  final Future<void> supabase = Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
    authOptions: const FlutterAuthClientOptions(
      localStorage: SecureSessionStorage(),
    ),
  );
  final Future<bool> firebase = _startFirebase();
  final Future<SharedPreferences> settings = SharedPreferences.getInstance();
  await supabase;
  final bool firebaseInitialized = await firebase;
  final SharedPreferences prefs = await settings;

  configureDependencies(prefs);

  // Respect the Remember Me setting.
  if (!getIt<LocalSettingsStore>().rememberMe && Supabase.instance.client.auth.currentSession != null) {
    await Supabase.instance.client.auth.signOut();
  }

  // Initialize push notifications without blocking startup.
  if (firebaseInitialized) {
    unawaited(getIt<PushService>().init());
  }

  GlassGuard.start();
  runApp(const RaqimoApp());
}

/// Crash reports and push. Optional: false when it could not start.
Future<bool> _startFirebase() async {
  try {
    await Firebase.initializeApp(
      // Android reads google-services.json. The generated options cover iPhone
      // only and throw here, which silently turned off push on every Android.
      options: defaultTargetPlatform == TargetPlatform.android ? null : DefaultFirebaseOptions.currentPlatform,
    );

    // Enable Crashlytics in Profile and Release builds.
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      !kDebugMode,
    );

    // Capture uncaught Flutter framework errors.
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

    // Capture uncaught asynchronous errors outside Flutter callbacks.
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(
        FirebaseCrashlytics.instance.recordError(
          error,
          stack,
          fatal: true,
        ),
      );

      return true;
    };

    debugPrint('Firebase and Crashlytics initialized successfully.');
    return true;
  } catch (error, stack) {
    debugPrint('Firebase initialization failed: $error');

    debugPrintStack(stackTrace: stack);
    return false;
  }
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
