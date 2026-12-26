import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/theme/app_colors.dart';
import 'package:raqimo/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:raqimo/l10n/app_localizations.dart';

import '../../support/screens.dart';

void main() {
  setUpAll(loadScreenFonts);

  for (final (String lang, Size size, double text, bool dark) in const <(String, Size, double, bool)>[
    ('en', Size(402, 874), 1, true),
    ('ar', Size(402, 874), 1, false),
    ('en', Size(320, 568), 1.5, true),
    ('ar', Size(320, 568), 1.5, true),
  ]) {
    testWidgets('$lang $size x$text: three pages, only the last says Get started', (WidgetTester tester) async {
      phone(tester, size);
      final AppLocalizations l = await AppLocalizations.delegate.load(Locale(lang));
      final String name = 'onb_${lang}_${size.width.toInt()}';
      await shootFrame(tester, '${name}_1', screen(const OnboardingPage(), lang: lang, text: text, dark: dark));
      expect(find.text(l.onboardingSlide1Title), findsOneWidget);
      expect(find.text(l.onboardingGetStarted), findsNothing);
      // Space, whatever theme the phone or the person has.
      expect(tester.widgetList<ColoredBox>(find.byType(ColoredBox)).map((ColoredBox b) => b.color),
          contains(AppColors.space));

      // Swipe the way this language reads.
      final double dx = (lang == 'ar' ? 1 : -1) * size.width * 0.8;
      for (int i = 2; i <= 3; i++) {
        await tester.fling(find.byType(PageView), Offset(dx, 0), 1500);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await saveShot(tester, '${name}_$i');
      }
      expect(find.text(l.onboardingSlide3Title), findsOneWidget);
      expect(find.text(l.onboardingGetStarted), findsOneWidget);
    });
  }
}
