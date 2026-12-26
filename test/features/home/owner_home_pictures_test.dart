import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/ui/ui.dart';

import '../../support/screens.dart';
import '_owner_home_harness.dart';

void main() {
  setUpAll(loadScreenFonts);

  for (final (String lang, bool dark, String name) in <(String, bool, String)>[
    ('en', true, 'Nour Store'),
    ('ar', false, 'متجر نور'),
  ]) {
    testWidgets('Home fits a phone: $lang', (WidgetTester tester) async {
      phone(tester);
      await shootFrame(
        tester,
        'home_$lang',
        screen(OwnerHomeHarness(cfg: const FakeHomeData(), bar: RqAppBar(title: name)), lang: lang, dark: dark),
        const Duration(seconds: 2),
      );
      expect(find.byType(RqHeroCard), findsOneWidget);
    });
  }
}
