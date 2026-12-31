import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/presentation/boot_intro.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/l10n/app_localizations.dart';
import 'package:splash_events/splash_events.dart';

Widget _app({bool ready = true, int run = 0, String lang = 'en', bool still = false}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: BootIntroGate(ready: ready, run: run, child: child!),
      ),
      home: const Scaffold(body: Text('HOME')),
    );

/// A test has no video player: the event alone stays for a moment, then leaves.
Future<void> _playOut(WidgetTester tester) async {
  for (int ms = 0; ms < 5000; ms += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('every start plays the intro, then the app is there', (WidgetTester tester) async {
    await tester.pumpWidget(_app());
    expect(find.byType(SplashEvents), findsOneWidget);
    await _playOut(tester);
    expect(find.byType(SplashEvents), findsNothing);
  });

  testWidgets('signing out plays it again', (WidgetTester tester) async {
    await tester.pumpWidget(_app());
    await _playOut(tester);
    await tester.pumpWidget(_app(run: 1));
    expect(find.byType(SplashEvents), findsOneWidget);
    await _playOut(tester);
    expect(find.byType(SplashEvents), findsNothing);
  });

  testWidgets('it waits on its last picture until the session is known', (WidgetTester tester) async {
    await tester.pumpWidget(_app(ready: false));
    await _playOut(tester);
    expect(find.byType(SplashEvents), findsOneWidget);
    await tester.pumpWidget(_app());
    await _playOut(tester);
    expect(find.byType(SplashEvents), findsNothing);
  });

  testWidgets('after signing out it waits for the session again', (WidgetTester tester) async {
    await tester.pumpWidget(_app());
    await _playOut(tester);
    await tester.pumpWidget(_app(run: 1, ready: false));
    await _playOut(tester);
    expect(find.byType(SplashEvents), findsOneWidget);
    await tester.pumpWidget(_app(run: 1));
    await _playOut(tester);
    expect(find.byType(SplashEvents), findsNothing);
  });

  testWidgets('a tap skips it', (WidgetTester tester) async {
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tapAt(const Offset(200, 300));
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(SplashEvents), findsNothing);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('reduced motion: no film at all', (WidgetTester tester) async {
    await tester.pumpWidget(_app(still: true));
    expect(find.byType(SplashEvents), findsNothing);
    expect(find.text('HOME'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });
}
