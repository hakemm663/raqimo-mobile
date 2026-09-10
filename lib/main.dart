import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/supabase_config.dart';
import 'core/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Auth config is injected at build time — never hardcoded (see
  // SupabaseConfig / README "Setup"). Without it, show a clear message
  // instead of crashing on a bad initialize().
  if (!SupabaseConfig.isConfigured) {
    runApp(const _MissingSupabaseConfigApp());
    return;
  }

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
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
