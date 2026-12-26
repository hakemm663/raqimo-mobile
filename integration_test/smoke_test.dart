// The first minute of a new user, on a real device or emulator:
// intro -> onboarding -> sign-in -> form checks, in English and Arabic.
//
// Needs no account and signs nobody in, so CI runs it with the example config:
//
//   flutter test integration_test/smoke_test.dart --flavor dev \
//     --dart-define-from-file=dart_defines.prod.example.json
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:raqimo/core/di/injection.dart';
import 'package:raqimo/core/settings/cubit/locale_cubit.dart';
import 'package:raqimo/core/settings/local_settings_store.dart';
import 'package:raqimo/features/auth/presentation/pages/sign_in_page.dart';
import 'package:raqimo/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:raqimo/l10n/app_localizations.dart';
import 'package:raqimo/main.dart' as app;
import 'package:shared_preferences/shared_preferences.dart';

/// Pumps real frames until [finder] shows. The stars and the intro never stop
/// moving, so `pumpAndSettle` would wait for ever.
Future<void> waitFor(WidgetTester tester, Finder finder, {int seconds = 60}) async {
  final Stopwatch watch = Stopwatch()..start();
  while (finder.evaluate().isEmpty) {
    if (watch.elapsed.inSeconds > seconds) fail('Not on screen after $seconds s: $finder');
    await tester.pump(const Duration(milliseconds: 100));
  }
  // Let a page change finish before the next tap.
  for (int i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a new user gets from the first start to sign-in', (WidgetTester tester) async {
    await (await SharedPreferences.getInstance()).clear();
    // main() installs the crash reporter; the test needs its own handler back.
    final FlutterExceptionHandler? onError = FlutterError.onError;
    await app.main();
    FlutterError.onError = onError;
    getIt<LocaleCubit>().setLocale(const Locale('en'));

    AppLocalizations l = await AppLocalizations.delegate.load(const Locale('en'));
    await waitFor(tester, find.byType(OnboardingPage));
    await waitFor(tester, find.text(l.onboardingSlide1Title).hitTestable());
    await tester.tap(find.text(l.onboardingNext));
    await waitFor(tester, find.text(l.onboardingSlide2Title).hitTestable());
    await tester.tap(find.text(l.onboardingNext));
    await waitFor(tester, find.text(l.onboardingSlide3Title).hitTestable());
    await tester.tap(find.text(l.onboardingGetStarted));

    await waitFor(tester, find.byType(SignInPage));
    expect(getIt<LocalSettingsStore>().onboardingSeen, isTrue, reason: 'onboarding shows once per install');

    // An empty form is stopped on the phone, before any request.
    await tester.ensureVisible(find.text(l.authSignIn));
    await tester.tap(find.text(l.authSignIn));
    await waitFor(tester, find.text(l.authInvalidEmail));
    expect(find.text(l.authMinPassword), findsOneWidget);

    getIt<LocaleCubit>().setLocale(const Locale('ar'));
    l = await AppLocalizations.delegate.load(const Locale('ar'));
    await waitFor(tester, find.text(l.authSignIn));
    expect(Directionality.of(tester.element(find.text(l.authSignIn))), TextDirection.rtl);
  });
}
