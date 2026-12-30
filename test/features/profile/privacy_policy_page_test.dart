import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/features/profile/presentation/pages/privacy_policy_page.dart';
import 'package:raqimo/l10n/app_localizations.dart';

/// The policy fits a small phone with large text, in both languages.
/// With SCREENS_DIR set, it also saves pictures of the whole page.
void main() {
  final String? dir = Platform.environment['SCREENS_DIR'];

  setUpAll(() async {
    if (dir == null) return;
    for (final (String family, String file) in <(String, String)>[
      ('Plus Jakarta Sans', 'PlusJakartaSans'),
      ('Cairo', 'Cairo'),
    ]) {
      final FontLoader loader = FontLoader(family);
      for (final String weight in <String>['Regular', 'Medium', 'SemiBold', 'Bold']) {
        loader.addFont(rootBundle.load('assets/fonts/$file-$weight.ttf'));
      }
      await loader.load();
    }
  });

  Future<void> show(WidgetTester tester, String language, Size size, double scale) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final GlobalKey shot = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(
      key: shot,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: language == 'ar' ? AppTheme.light : AppTheme.dark,
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: const PrivacyPolicyPage(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    if (dir == null || scale != 1) return;
    await tester.runAsync(() async {
      final RenderRepaintBoundary box = shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final ui.Image image = await box.toImage(pixelRatio: 2);
      final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/privacy_$language.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  test('uploaded files are removed with the account, a business keeps its own (#43)', () {
    final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
    final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));
    expect(en.ppSection5Body, allOf(contains('are removed too'), contains('the business keeps them')));
    expect(en.ppSection5Body, isNot(contains('email us')));
    expect(ar.ppSection5Body, allOf(contains('وتُحذف أيضًا الملفات المرفوعة'), isNot(contains('راسلنا'))));
    expect(en.deleteAccountBody, contains('uploaded files'));
    expect(ar.deleteAccountBody, contains('الملفات المرفوعة'));
  });

  for (final String language in <String>['en', 'ar']) {
    testWidgets('$language: every part is on the page', (WidgetTester tester) async {
      await show(tester, language, Size(430, dir == null ? 9000 : 3700), 1);
      final AppLocalizations l = lookupAppLocalizations(Locale(language));
      for (final String body in <String>[l.ppSection1Body, l.ppSection4Body, l.ppSection5Body, l.ppSection9Body]) {
        expect(find.text(body), findsOneWidget);
      }
    });
    testWidgets('$language: fits 320 px with large text', (WidgetTester tester) async {
      await show(tester, language, const Size(320, 9000), 1.6);
    });
  }
}
