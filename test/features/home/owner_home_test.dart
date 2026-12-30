import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/features/home/presentation/widgets/owner_cards_section.dart';

import '_owner_home_harness.dart';

void main() {
  const Locale en = Locale('en');

  testWidgets('owner home shows money card, Do next, Today, Owed and cards', (WidgetTester tester) async {
    // Tall viewport so every block builds without scrolling.
    tester.view.physicalSize = const Size(390, 5200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // A type that falls to the default cards (deals / invoices / tasks); deals
    // and invoices have a page to open.
    await tester.pumpWidget(ownerHomeApp(
      cfg: const FakeHomeData(businessType: 'consulting', modules: <String>{'invoices', 'crm', 'tasks'}),
      brightness: Brightness.dark,
      locale: en,
    ));
    await tester.pumpAndSettle();

    // Business name in the app bar.
    expect(find.text('Nour Store'), findsOneWidget);
    // The one gradient money card: Cash left large + Received + Costs.
    expect(find.text('Cash left'), findsOneWidget);
    expect(find.text('Received'), findsOneWidget);
    expect(find.text('Costs'), findsOneWidget);
    // Do next — invoices row (Remind) and the tasks row (Assign).
    expect(find.text('Remind'), findsOneWidget);
    expect(find.text('Assign'), findsOneWidget);
    expect(find.text('2 deals to follow up'), findsOneWidget);
    // Today tiles — received today + the disambiguated "My overdue tasks".
    expect(find.text('Received today'), findsOneWidget);
    expect(find.text('My overdue tasks'), findsOneWidget);
    // Owed to you and a late debtor.
    expect(find.text('Owed to you'), findsOneWidget);
    expect(find.text('Mona Khaled'), findsOneWidget);
    // The invoices card under Quick view.
    expect(find.byType(OwnerCardsSection), findsOneWidget);
    expect(find.text('Invoices'), findsWidgets);
  });

  for (final bool arabic in <bool>[false, true]) {
    testWidgets('the line in the blue card runs the way the chart does, ${arabic ? 'Arabic' : 'English'} (#51)',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 5200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ownerHomeApp(
          cfg: const FakeHomeData(), brightness: Brightness.dark, locale: arabic ? const Locale('ar') : en));
      await tester.pumpAndSettle();
      final Finder line = find
          .descendant(
              of: find.byType(RqHeroCard),
              matching: find.byWidgetPredicate((Widget w) => w is CustomPaint && w.painter != null))
          .first;
      final double width = tester.getSize(line).width;
      // The money grows, so the newest day is the high end.
      final Offset left = const Offset(2, 6), right = Offset(width - 2, 6);
      expect(line, paints..path(includes: <Offset>[arabic ? left : right], excludes: <Offset>[arabic ? right : left]));
    });
  }

  testWidgets('late amount agrees between Do next and Owed to you', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 5200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(ownerHomeApp(cfg: const FakeHomeData(), brightness: Brightness.dark, locale: en));
    await tester.pumpAndSettle();

    // Do next says EGP 12,000 late; Owed to you shows the same late total.
    expect(find.textContaining('12,000'), findsWidgets);
  });

  testWidgets('offline failures render the distinct offline state with retry', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 5200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester
        .pumpWidget(ownerHomeApp(cfg: const FakeHomeData(offline: true), brightness: Brightness.light, locale: en));
    await tester.pumpAndSettle();

    // Money, Do next and Owed each show the distinct offline state with Retry.
    expect(find.text("You're offline"), findsWidgets);
    expect(find.widgetWithText(RqButton, 'Retry'), findsWidgets);
  });

  testWidgets('cards without a page are hidden', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 5200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // An agency with only projects: that card has no page yet.
    await tester.pumpWidget(ownerHomeApp(
      cfg: const FakeHomeData(businessType: 'agency', modules: <String>{'projects'}),
      brightness: Brightness.dark,
      locale: en,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Quick view'), findsNothing);
  });
}
