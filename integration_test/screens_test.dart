// Raqimo mobile screen audit — the twin of the web `npm run ui:audit`.
// Signs in with a TEST account and screenshots every routed screen in
// dark/light × EN/AR. Run on a simulator/emulator:
//
//   flutter drive \
//     --driver=test_driver/integration_test.dart \
//     --target=integration_test/screens_test.dart \
//     --dart-define=AUDIT_EMAIL=you@test.com --dart-define=AUDIT_PASSWORD=...
//
// PNGs land in build/screens/<combo>/<route>.png. Credentials come only from
// --dart-define and are never printed.
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:raqimo/core/di/injection.dart';
import 'package:raqimo/core/settings/cubit/locale_cubit.dart';
import 'package:raqimo/core/settings/cubit/theme_cubit.dart';
import 'package:raqimo/core/widgets/gradient_button.dart';
import 'package:raqimo/main.dart' as app;

const String _email = String.fromEnvironment('AUDIT_EMAIL');
const String _password = String.fromEnvironment('AUDIT_PASSWORD');

/// Every go_router screen. Add new routes here as they are created.
const List<String> _routes = <String>[
  '/home',
  '/invoices',
  '/reports',
  '/more',
  '/ai-chat',
  '/notifications',
  '/profile',
  '/account',
];

/// The app has looping animations (intro dial, skeletons), so never
/// pumpAndSettle — pump real frames for a fixed time instead.
Future<void> _settle(WidgetTester t, [int ms = 1500]) async {
  for (int i = 0; i < ms ~/ 50; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  final IntegrationTestWidgetsFlutterBinding binding =
      IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('screen audit', (WidgetTester t) async {
    expect(_email.isNotEmpty && _password.isNotEmpty, isTrue,
        reason: 'Pass --dart-define=AUDIT_EMAIL=... and AUDIT_PASSWORD=...');
    await app.main();
    await _settle(t, 6000); // native splash + boot intro + session restore
    if (Platform.isAndroid) await binding.convertFlutterSurfaceToImage();

    // Sign in if needed (fields: email, password; first GradientButton = Sign in).
    if (find.byType(TextFormField).evaluate().length >= 2) {
      await binding.takeScreenshot('auth/sign-in');
      await t.enterText(find.byType(TextFormField).at(0), _email);
      await t.enterText(find.byType(TextFormField).at(1), _password);
      await t.tap(find.byType(GradientButton).first);
      await _settle(t, 6000);
    }

    final List<(String, ThemeMode, Locale)> combos =
        <(String, ThemeMode, Locale)>[
      ('dark-en', ThemeMode.dark, const Locale('en')),
      ('light-en', ThemeMode.light, const Locale('en')),
      ('dark-ar', ThemeMode.dark, const Locale('ar')),
      ('light-ar', ThemeMode.light, const Locale('ar')),
    ];
    for (final (String id, ThemeMode mode, Locale locale) in combos) {
      getIt<ThemeCubit>().setMode(mode);
      getIt<LocaleCubit>().setLocale(locale);
      await _settle(t, 600);
      for (final String route in _routes) {
        GoRouter.of(t.element(find.byType(Scaffold).first)).go(route);
        await _settle(t, 2500);
        await binding.takeScreenshot('$id${route.replaceAll('/', '_')}');
      }
    }
  });
}
