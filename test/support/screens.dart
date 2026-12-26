import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/core/ui/rq_sky.dart';
import 'package:raqimo/l10n/app_localizations.dart';

/// Pictures of screens for the eye of a person. They are written only when
/// SCREENS_DIR is set; without it the same tests still build every screen.
final String? _dir = Platform.environment['SCREENS_DIR'];
final GlobalKey _shot = GlobalKey();

/// The real fonts, for pictures. Call it in `setUpAll`.
Future<void> loadScreenFonts() async {
  if (_dir == null) return;
  Future<void> load(String family, Iterable<String> files) {
    final FontLoader loader = FontLoader(family);
    for (final String f in files) {
      loader.addFont(File(f).readAsBytes().then((Uint8List b) => ByteData.sublistView(b)));
    }
    return loader.load();
  }

  const List<String> w = <String>['Regular', 'Medium', 'SemiBold', 'Bold'];
  await load('Plus Jakarta Sans', w.map((String x) => 'assets/fonts/PlusJakartaSans-$x.ttf'));
  await load('Cairo', w.map((String x) => 'assets/fonts/Cairo-$x.ttf'));
  final String? icons = Platform.environment['ICON_FONT'];
  if (icons != null) await load('MaterialIcons', <String>[icons]);
}

/// Gives the screen the size of a phone, until the end of the test.
void phone(WidgetTester tester, [Size size = const Size(402, 874)]) {
  tester.view
    ..physicalSize = size * 2
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

/// [page] as the app shows it: theme, language, text size, stars behind.
Widget screen(Widget page, {String lang = 'en', bool dark = true, double text = 1}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: dark ? AppTheme.dark : AppTheme.light,
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text), disableAnimations: true),
        child: child!,
      ),
      home: RqSky(child: page),
    );

/// The same for pages that open others through the app's [router].
Widget routedScreen(RouterConfig<Object> router, {String lang = 'en', bool dark = true, double text = 1}) =>
    MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: dark ? AppTheme.dark : AppTheme.light,
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text), disableAnimations: true),
        child: RqSky(child: child!),
      ),
    );

/// Shows [app], lets pictures load, moves [at] forward and saves the screen.
Future<void> shootFrame(WidgetTester tester, String name, Widget app,
    [Duration at = const Duration(milliseconds: 400)]) async {
  await tester.pumpWidget(RepaintBoundary(key: _shot, child: app));
  if (_dir != null) {
    await tester.runAsync(() async {
      final BuildContext context = tester.element(find.byType(WidgetsApp));
      await precacheImage(const AssetImage('assets/brand/raqimo_icon.png'), context);
      await Future<void>.delayed(const Duration(milliseconds: 250));
    });
  }
  await tester.pump();
  await tester.pump(at);
  expect(tester.takeException(), isNull, reason: name);
  await saveShot(tester, name);
}

/// Saves what [shootFrame] put on the screen, as it is now.
Future<void> saveShot(WidgetTester tester, String name) async {
  if (_dir == null) return;
  await tester.runAsync(() async {
    final RenderRepaintBoundary box = _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image image = await box.toImage(pixelRatio: 2);
    final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}
