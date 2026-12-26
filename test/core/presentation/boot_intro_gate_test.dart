import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/presentation/boot_intro.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/core/ui/rq_motion.dart';
import 'package:raqimo/l10n/app_localizations.dart';

import '../../support/screens.dart';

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

/// The film and its way out, frame after frame like on a phone.
Future<void> _playOut(WidgetTester tester) async {
  for (int ms = 0; ms < RqMotion.intro.inMilliseconds + RqMotion.introOut.inMilliseconds + 200; ms += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUpAll(loadScreenFonts);

  testWidgets('every start plays the intro, then the app is there', (WidgetTester tester) async {
    await tester.pumpWidget(_app());
    expect(find.byType(BootIntro), findsOneWidget);
    await _playOut(tester);
    expect(find.byType(BootIntro), findsNothing);
  });

  testWidgets('signing out plays it again', (WidgetTester tester) async {
    await tester.pumpWidget(_app());
    await _playOut(tester);
    await tester.pumpWidget(_app(run: 1));
    expect(find.byType(BootIntro), findsOneWidget);
    await _playOut(tester);
    expect(find.byType(BootIntro), findsNothing);
  });

  testWidgets('it waits on its last picture until the session is known', (WidgetTester tester) async {
    await tester.pumpWidget(_app(ready: false));
    await _playOut(tester);
    expect(find.byType(BootIntro), findsOneWidget);
    await tester.pumpWidget(_app());
    await _playOut(tester);
    expect(find.byType(BootIntro), findsNothing);
  });

  testWidgets('a tap skips it', (WidgetTester tester) async {
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tapAt(const Offset(200, 300));
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(BootIntro), findsNothing);
  });

  testWidgets('reduced motion: no film at all', (WidgetTester tester) async {
    await tester.pumpWidget(_app(still: true));
    expect(find.byType(BootIntro), findsNothing);
    expect(find.text('HOME'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  for (final Size size in const <Size>[Size(320, 568), Size(402, 874), Size(480, 960)]) {
    testWidgets('the icon starts as the system splash left it and stays in the middle at $size',
        (WidgetTester tester) async {
      phone(tester, size);
      await tester.pumpWidget(_app(lang: size.width == 402 ? 'ar' : 'en'));
      final Finder icon = find.byKey(const ValueKey<String>('intro-icon'));
      expect(tester.getSize(icon), const Size.square(BootIntro.splashIcon));
      for (final int ms in const <int>[0, 500, 800, 1200]) {
        await tester.pump(Duration(milliseconds: ms));
        expect((tester.getCenter(icon) - size.center(Offset.zero)).distance, lessThan(0.6));
      }
      expect(tester.takeException(), isNull);
      await _playOut(tester);
    });
  }

  testWidgets('pictures', (WidgetTester tester) async {
    phone(tester);
    for (final String lang in <String>['en', 'ar']) {
      for (final int ms in <int>[0, 700, 2300]) {
        await tester.pumpWidget(const SizedBox());
        await shootFrame(tester, 'intro_${lang}_$ms', _app(lang: lang), Duration(milliseconds: ms));
      }
    }
  });
}
