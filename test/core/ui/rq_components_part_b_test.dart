import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/theme/app_colors.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/core/ui/ui.dart';

/// Pumps [child] under the app theme with a chosen platform, brightness,
/// direction and text scale.
Future<void> pump(
  WidgetTester tester,
  Widget child, {
  TargetPlatform platform = TargetPlatform.android,
  bool dark = true,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1.0,
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: (dark ? AppTheme.dark : AppTheme.light).copyWith(platform: platform),
      home: Builder(
        builder: (BuildContext context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: Directionality(textDirection: direction, child: child),
        ),
      ),
    ),
  );
}

void main() {
  group('RqAppBar', () {
    for (final TargetPlatform p
        in <TargetPlatform>[TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets('shows title on $p', (WidgetTester tester) async {
        await pump(
          tester,
          const Scaffold(appBar: RqAppBar(title: 'Invoices')),
          platform: p,
        );
        expect(find.text('Invoices'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('RqNavBar', () {
    const List<RqNavItem> items = <RqNavItem>[
      RqNavItem(icon: Icons.home_outlined, label: 'Home'),
      RqNavItem(icon: Icons.receipt_long_outlined, label: 'Invoices'),
      RqNavItem(icon: Icons.person_outline, label: 'Me'),
    ];

    for (final TargetPlatform p
        in <TargetPlatform>[TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets('reports taps on $p', (WidgetTester tester) async {
        int selected = 0;
        await pump(
          tester,
          Scaffold(
            bottomNavigationBar: RqNavBar(
              items: items,
              currentIndex: selected,
              onChanged: (int i) => selected = i,
            ),
          ),
          platform: p,
        );
        await tester.tap(find.bySemanticsLabel('Invoices'));
        expect(selected, 1);
      });
    }

    testWidgets('renders at 320px with 1.5x text in Arabic without overflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            ),
          ),
          home: Scaffold(
            bottomNavigationBar: RqNavBar(
              items: const <RqNavItem>[
                RqNavItem(icon: Icons.home_outlined, label: 'الرئيسية'),
                RqNavItem(icon: Icons.receipt_long_outlined, label: 'الفواتير'),
                RqNavItem(icon: Icons.insights_outlined, label: 'التقارير'),
                RqNavItem(icon: Icons.work_outline, label: 'العمل'),
                RqNavItem(icon: Icons.grid_view_outlined, label: 'المزيد'),
              ],
              currentIndex: 0,
              onChanged: (_) {},
              onCreate: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel('المزيد'), findsOneWidget);
    });

    testWidgets('the Create button fires on the small bar',
        (WidgetTester tester) async {
      bool created = false;
      await pump(
        tester,
        Scaffold(
          bottomNavigationBar: RqNavBar(
            items: items,
            currentIndex: 0,
            onChanged: (_) {},
            compact: true,
            onCreate: () => created = true,
          ),
        ),
      );
      // Create button is a separate round gradient action beside the pill.
      await tester.tap(find.byIcon(Icons.add_rounded));
      expect(created, isTrue);
    });

    testWidgets('icons meet 4.5:1 over a light scrolling list',
        (WidgetTester tester) async {
      await pump(
        tester,
        Scaffold(
          body: ListView(
            children: <Widget>[
              for (int i = 0; i < 30; i++) ListTile(title: Text('Row $i')),
            ],
          ),
          bottomNavigationBar: RqNavBar(
            items: items,
            currentIndex: 0,
            onChanged: (_) {},
          ),
        ),
        dark: false,
      );
      // Scroll content under the translucent pill.
      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
      for (final RqNavItem item in items) {
        final Icon t = tester.widget<Icon>(find.byIcon(item.icon));
        final double ratio =
            _contrastRatio(t.color!, const Color(0xFFFFFFFF));
        expect(ratio, greaterThanOrEqualTo(4.5),
            reason: '"${item.label}" contrast was $ratio');
      }
    });

    testWidgets('compact is ignored when animations are disabled',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Scaffold(
            bottomNavigationBar: RqNavBar(
              items: items,
              currentIndex: 0,
              onChanged: (_) {},
              compact: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(AnimatedContainer)).height, RqNavBar.pillHeight);
    });

    for (final TextDirection dir in TextDirection.values) {
      testWidgets('a finger sliding along the bar opens the tab it leaves on: $dir', (WidgetTester tester) async {
        final List<int?> over = <int?>[];
        int? opened;
        await tester.pumpWidget(MaterialApp(
          builder: (_, Widget? child) => Directionality(textDirection: dir, child: child!),
          home: Scaffold(
            bottomNavigationBar:
                RqNavBar(items: items, currentIndex: 0, onHover: over.add, onChanged: (int i) => opened = i),
          ),
        ));
        await tester.pumpAndSettle();
        expect(find.text('Home'), findsNothing); // the title has faded
        final TestGesture finger = await tester.startGesture(tester.getCenter(find.byIcon(Icons.home_outlined)));
        final Offset end = tester.getCenter(find.byIcon(Icons.person_outline));
        final Offset step = (end - tester.getCenter(find.byIcon(Icons.home_outlined))) / 10;
        for (int i = 0; i < 10; i++) {
          await finger.moveBy(step);
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(find.text('Me'), findsOneWidget);
        expect(opened, isNull);
        await finger.up();
        await tester.pumpAndSettle();
        expect(opened, 2);
        expect(over, containsAllInOrder(<int?>[1, 2, null]));
      });
    }
  });

  group('RqDialog', () {
    for (final TargetPlatform p
        in <TargetPlatform>[TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets('confirm returns true on $p', (WidgetTester tester) async {
        bool? result;
        await pump(
          tester,
          Scaffold(
            body: Builder(
              builder: (BuildContext context) => Center(
                child: RqButton.primary(
                  label: 'Open',
                  expand: false,
                  onPressed: () async {
                    result = await RqDialog.confirm(
                      context: context,
                      title: 'Delete invoice?',
                      message: 'This cannot be undone.',
                      confirmLabel: 'Delete',
                      cancelLabel: 'Cancel',
                      destructive: true,
                    );
                  },
                ),
              ),
            ),
          ),
          platform: p,
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(find.text('Delete invoice?'), findsOneWidget);
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(result, isTrue);
      });
    }
  });

  testWidgets('RqMoneyField shows currency and filters to digits',
      (WidgetTester tester) async {
    final TextEditingController c = TextEditingController();
    addTearDown(c.dispose);
    await pump(
      tester,
      Scaffold(
        body: RqMoneyField(controller: c, currency: 'EGP', label: 'Amount'),
      ),
    );
    expect(find.text('EGP'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '12,500.5');
    expect(c.text, '12500.5');
    for (final (String typed, String kept) in <(String, String)>[('12a', '12'), ('12,500', '12500'), ('12,5', '12.5'), ('١٢٬٥٠٠٫٧٥', '12500.75')]) {
      await tester.enterText(find.byType(TextField), typed);
      expect(c.text, kept);
    }
  });

  testWidgets('RqSearchField clear button empties the field',
      (WidgetTester tester) async {
    final TextEditingController c = TextEditingController();
    addTearDown(c.dispose);
    await pump(
      tester,
      Scaffold(body: RqSearchField(controller: c, hint: 'Search')),
    );
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    expect(c.text, isEmpty);
  });

  testWidgets('RqSelect picks an option', (WidgetTester tester) async {
    int? chosen;
    await pump(
      tester,
      Scaffold(
        body: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => RqSelect<int>(
            label: 'Status',
            hint: 'Choose',
            value: chosen,
            options: const <RqSelectOption<int>>[
              RqSelectOption<int>(value: 1, label: 'Paid'),
              RqSelectOption<int>(value: 2, label: 'Overdue'),
            ],
            onChanged: (int v) => setState(() => chosen = v),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Overdue'));
    await tester.pumpAndSettle();
    expect(chosen, 2);
    expect(find.text('Overdue'), findsOneWidget);
  });

  testWidgets('RqDatePicker (Android) reports a date', (WidgetTester tester) async {
    DateTime? picked;
    await pump(
      tester,
      Scaffold(
        body: RqDatePicker(
          label: 'Date',
          initialDate: DateTime(2026, 6, 15),
          onChanged: (DateTime d) => picked = d,
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(picked, DateTime(2026, 6, 15));
  });

  testWidgets('RqSegmented reports a tap', (WidgetTester tester) async {
    int idx = 0;
    await pump(
      tester,
      Scaffold(
        body: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => RqSegmented(
            segments: const <String>['Day', 'Week', 'Month'],
            index: idx,
            onChanged: (int i) => setState(() => idx = i),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Month'));
    await tester.pump();
    expect(idx, 2);
  });

  testWidgets('RqTabs reports a tap', (WidgetTester tester) async {
    int idx = 0;
    await pump(
      tester,
      Scaffold(
        body: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => RqTabs(
            tabs: const <String>['Open', 'Paid', 'Overdue'],
            index: idx,
            onChanged: (int i) => setState(() => idx = i),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Paid'));
    await tester.pumpAndSettle();
    expect(idx, 1);
  });

  testWidgets('RqTimeline renders entries', (WidgetTester tester) async {
    await pump(
      tester,
      const Scaffold(
        body: SingleChildScrollView(
          child: RqTimeline(
            entries: <RqTimelineEntry>[
              RqTimelineEntry(
                  title: 'Created', meta: '09:00', state: RqTimelineState.done),
              RqTimelineEntry(
                  title: 'Sent', subtitle: 'to customer', state: RqTimelineState.current),
              RqTimelineEntry(title: 'Paid', state: RqTimelineState.upcoming),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Created'), findsOneWidget);
    expect(find.text('to customer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('RqBadge shows its label', (WidgetTester tester) async {
    await pump(
      tester,
      const Scaffold(
        body: Center(child: RqBadge(label: 'Overdue', variant: RqBadgeVariant.danger)),
      ),
    );
    expect(find.text('Overdue'), findsOneWidget);
  });

  testWidgets('RqAvatar derives initials from a name', (WidgetTester tester) async {
    await pump(
      tester,
      const Scaffold(body: Center(child: RqAvatar(name: 'Mona Saleh'))),
    );
    expect(find.text('MS'), findsOneWidget);
  });

  testWidgets('RqOfflineBanner shows message and retry', (WidgetTester tester) async {
    int retries = 0;
    await pump(
      tester,
      Scaffold(
        body: RqOfflineBanner(
          message: 'You are offline',
          retryLabel: 'Retry',
          onRetry: () => retries++,
        ),
      ),
    );
    expect(find.text('You are offline'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });

  testWidgets('RqActionBar lays out primary and secondary', (WidgetTester tester) async {
    int primary = 0;
    await pump(
      tester,
      Scaffold(
        bottomNavigationBar: RqActionBar(
          secondary: RqButton.ghost(label: 'Cancel', onPressed: () {}),
          primary: RqButton.primary(label: 'Save', onPressed: () => primary++),
        ),
      ),
    );
    expect(find.text('Cancel'), findsOneWidget);
    await tester.tap(find.text('Save'));
    expect(primary, 1);
  });

  testWidgets('RqStatusBadge shows its label', (WidgetTester tester) async {
    await pump(
      tester,
      const Scaffold(
        body: Center(child: RqStatusBadge(label: 'Paid', tone: RqStatusTone.positive)),
      ),
    );
    expect(find.text('Paid'), findsOneWidget);
  });

  testWidgets('RqStepper increments and clamps at min', (WidgetTester tester) async {
    int qty = 0;
    await pump(
      tester,
      Scaffold(
        body: Center(
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) => RqStepper(
              value: qty,
              min: 0,
              onChanged: (int v) => setState(() => qty = v),
            ),
          ),
        ),
      ),
    );
    // Minus is disabled at min: tapping does nothing.
    await tester.tap(find.byIcon(Icons.remove_rounded));
    expect(qty, 0);
    await tester.tap(find.byIcon(Icons.add_rounded));
    expect(qty, 1);
  });

  testWidgets('RqProductTile shows name and price', (WidgetTester tester) async {
    await pump(
      tester,
      const Scaffold(
        body: RqProductTile(name: 'Latte', unitPrice: 45, currency: 'EGP'),
      ),
    );
    expect(find.text('Latte'), findsOneWidget);
    expect(find.text('EGP 45'), findsOneWidget);
  });

  testWidgets('RqProductTile out of stock disables tap',
      (WidgetTester tester) async {
    bool tapped = false;
    await pump(
      tester,
      Scaffold(
        body: RqProductTile(
          name: 'Latte',
          unitPrice: 45,
          currency: 'EGP',
          outOfStock: true,
          outOfStockLabel: 'Sold out',
          onTap: () => tapped = true,
        ),
      ),
    );
    expect(find.text('Sold out'), findsOneWidget);
    await tester.tap(find.byType(RqProductTile));
    expect(tapped, isFalse);
  });

  testWidgets('RqMapCard renders child and footer', (WidgetTester tester) async {
    await pump(
      tester,
      const Scaffold(
        body: RqMapCard(
          footer: Text('12 Tahrir St'),
          child: ColoredBox(color: Colors.grey),
        ),
      ),
    );
    expect(find.text('12 Tahrir St'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('RqKeypadField appends and backspaces', (WidgetTester tester) async {
    String value = '';
    await pump(
      tester,
      Scaffold(
        body: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => RqKeypadField(
            value: value,
            currency: 'EGP',
            onChanged: (String v) => setState(() => value = v),
          ),
        ),
      ),
    );
    await tester.tap(find.text('5'));
    await tester.pump();
    expect(value, '5');
    await tester.tap(find.text('0'));
    await tester.pump();
    expect(value, '50');
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pump();
    expect(value, '5');
  });

  for (final TextDirection way in TextDirection.values) {
    testWidgets('RqChart: the box for any point stays inside the chart, $way', (WidgetTester tester) async {
      await pump(
        tester,
        Scaffold(
          body: Directionality(
            textDirection: way,
            child: Center(
              child: SizedBox(
                width: 300,
                child: RqChart(
                  summary: 'Money',
                  labels: const <String>['Oct', 'Nov', 'Dec'],
                  format: (double v) => 'EGP ${v.round()}',
                  series: const <RqChartSeries>[
                    RqChartSeries(label: 'Received', values: <double>[414500, 810000, 606000], color: Colors.blue),
                    RqChartSeries(label: 'Costs', values: <double>[773000, 808000, 475000], color: Colors.orange),
                    RqChartSeries(label: 'Left', values: <double>[-358500, -356500, -224687], kind: RqChartKind.line),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Rect chart = tester.getRect(find.byType(RqChart));
      final double end = way == TextDirection.ltr ? 0.95 : 0.05;
      for (final (double at, String value) in <(double, String)>[(1 - end, 'EGP 414500'), (0.5, 'EGP 810000'), (end, 'EGP 606000')]) {
        // Into the plot, past the axis numbers.
        final double x = chart.left + chart.width * at.clamp(0.18, 0.82);
        await tester.tapAt(Offset(x, chart.top + 90));
        await tester.pumpAndSettle();
        expect(find.text(value), findsOneWidget);
        final Rect box = tester.getRect(find.ancestor(of: find.text(value), matching: find.byType(IntrinsicWidth)));
        expect(chart.contains(box.topLeft) && chart.contains(box.bottomRight), isTrue, reason: '$box in $chart');
      }
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byType(IntrinsicWidth), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('RqDonut: a row shows its share in the middle, a second tap the total', (WidgetTester tester) async {
    await pump(
      tester,
      Scaffold(
        body: RqDonut(
          totalLabel: 'All',
          format: (double v) => '${v.round()} leads',
          shares: const <RqShare>[
            (label: 'Event', value: 7, color: Colors.teal),
            (label: 'Website', value: 3, color: Colors.blue),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('10 leads'), findsOneWidget);
    await tester.tap(find.text('Website'));
    await tester.pumpAndSettle();
    expect(find.text('3 leads'), findsNWidgets(2));
    await tester.tap(find.text('3 leads').last);
    await tester.pumpAndSettle();
    expect(find.text('10 leads'), findsOneWidget);
  });

  testWidgets('RqToast shows the message', (WidgetTester tester) async {
    await pump(
      tester,
      Scaffold(
        body: Builder(
          builder: (BuildContext context) => Center(
            child: RqButton.primary(
              label: 'Notify',
              expand: false,
              onPressed: () => RqToast.show(context, 'Saved',
                  variant: RqToastVariant.success),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Notify'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Saved'), findsOneWidget);
  });

  group('RqAppBar', () {
    testWidgets('home variant shows business name and date',
        (WidgetTester tester) async {
      await pump(
        tester,
        const Scaffold(
          appBar: RqAppBar.home(
            businessName: 'Raqimo Tech',
            date: 'Thursday, 24 December',
          ),
        ),
      );
      expect(find.text('Raqimo Tech'), findsOneWidget);
      expect(find.text('Thursday, 24 December'), findsOneWidget);
    });

    testWidgets('detail title is always centred', (WidgetTester tester) async {
      await pump(
        tester,
        Scaffold(
          appBar: RqAppBar(
            title: 'Invoice',
            actions: <Widget>[
              RqRoundButton(icon: Icons.more_horiz, onPressed: () {}),
            ],
          ),
        ),
      );
      final AppBar bar = tester.widget<AppBar>(find.byType(AppBar));
      expect(bar.centerTitle, isTrue);
      expect(find.text('Invoice'), findsOneWidget);
    });
  });

  group('RqSliverAppBar', () {
    testWidgets('search shows only with a callback; notifications badges',
        (WidgetTester tester) async {
      bool searched = false;
      await pump(
        tester,
        Scaffold(
          body: CustomScrollView(
            slivers: <Widget>[
              RqSliverAppBar(
                title: 'Sales',
                onSearch: () => searched = true,
                onNotifications: () {},
                hasUnread: true,
                bottom: const PreferredSize(
                  preferredSize: Size.fromHeight(40),
                  child: SizedBox(height: 40, child: Text('tabs')),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 800)),
            ],
          ),
        ),
      );
      expect(find.text('Sales'), findsWidgets);
      expect(find.text('tabs'), findsOneWidget);
      expect(find.byIcon(Icons.search_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.search_rounded));
      expect(searched, isTrue);
    });

    testWidgets('no search button without a callback',
        (WidgetTester tester) async {
      await pump(
        tester,
        const Scaffold(
          body: CustomScrollView(
            slivers: <Widget>[
              RqSliverAppBar(title: 'Reports'),
              SliverToBoxAdapter(child: SizedBox(height: 800)),
            ],
          ),
        ),
      );
      expect(find.byIcon(Icons.search_rounded), findsNothing);
    });
  });

  group('RqRowDivider', () {
    testWidgets('insets both edges; start follows reading direction in RTL',
        (WidgetTester tester) async {
      await pump(
        tester,
        const Scaffold(
          body: RqRowDivider(startInset: 56, endInset: 16),
        ),
        direction: TextDirection.rtl,
      );
      // What is drawn, not the parameters: Divider mirrors itself in Arabic.
      final Rect all = tester.getRect(find.byType(Divider));
      final Rect line = tester.getRect(find.descendant(
          of: find.byType(Divider), matching: find.byType(DecoratedBox)));
      expect(all.right - line.right, 56);
      expect(line.left - all.left, 16);
    });
  });

  group('RqButton primary gradient', () {
    test('white clears 4.5:1 over every heroCardGradient stop', () {
      for (final Color stop in AppColors.heroCardGradient) {
        final double ratio = _contrastRatio(const Color(0xFFFFFFFF), stop);
        expect(ratio, greaterThanOrEqualTo(4.5),
            reason: 'white over $stop was $ratio');
      }
    });

    testWidgets('primary fills with the darkened heroCardGradient',
        (WidgetTester tester) async {
      await pump(
        tester,
        Scaffold(
          body: Center(
            child: RqButton.primary(
              label: 'Save',
              expand: false,
              onPressed: () {},
            ),
          ),
        ),
      );
      final Ink ink = tester.widget<Ink>(find.byType(Ink));
      final BoxDecoration d = ink.decoration! as BoxDecoration;
      final LinearGradient g = d.gradient! as LinearGradient;
      expect(g.colors, AppColors.heroCardGradient);
    });
  });

  group('RqNavBar Create glyph', () {
    testWidgets('the white + carries a >=3:1 shadow boundary',
        (WidgetTester tester) async {
      await pump(
        tester,
        Scaffold(
          bottomNavigationBar: RqNavBar(
            items: const <RqNavItem>[
              RqNavItem(icon: Icons.home_outlined, label: 'Home'),
              RqNavItem(icon: Icons.receipt_long_outlined, label: 'Sales'),
              RqNavItem(icon: Icons.person_outline, label: 'Me'),
            ],
            currentIndex: 0,
            onChanged: (_) {},
            onCreate: () {},
          ),
        ),
      );
      final Icon plus = tester.widget<Icon>(find.byIcon(Icons.add_rounded));
      expect(plus.shadows, isNotNull);
      expect(plus.shadows!, isNotEmpty);
      final double ratio =
          _contrastRatio(const Color(0xFFFFFFFF), plus.shadows!.first.color);
      expect(ratio, greaterThanOrEqualTo(3.0),
          reason: 'glyph shadow boundary was $ratio');
    });
  });

  group('RqRoundButton touch target', () {
    testWidgets('fires from a 48x48 area, outside the 40 visual circle',
        (WidgetTester tester) async {
      bool tapped = false;
      await pump(
        tester,
        Scaffold(
          body: Center(
            child: RqRoundButton(
              icon: Icons.search_rounded,
              onPressed: () => tapped = true,
            ),
          ),
        ),
      );
      final Finder box = find.ancestor(
        of: find.byIcon(Icons.search_rounded),
        matching: find.byType(SizedBox),
      );
      final Size size = tester.getSize(box.first);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
      // Tap on the top axis: 21 px from the centre — outside the 40 visual
      // circle (radius 20) but inside the 48 hit circle (radius 24).
      final Offset tl = tester.getTopLeft(box.first);
      await tester.tapAt(tl + const Offset(24, 3));
      expect(tapped, isTrue);
    });
  });

  group('RqHeroCard', () {
    test('white clears 4.5:1 over every hero-card gradient stop', () {
      for (final Color stop in AppColors.heroCardGradient) {
        final double ratio =
            _contrastRatio(const Color(0xFFFFFFFF), stop);
        expect(ratio, greaterThanOrEqualTo(4.5),
            reason: 'white over $stop was $ratio');
      }
    });

    testWidgets('renders label, amount and two sub-values',
        (WidgetTester tester) async {
      await pump(
        tester,
        const Scaffold(
          body: RqHeroCard(
            label: 'Cash left this month',
            amount: 'EGP 35,663.70',
            subValues: <RqHeroSubValue>[
              RqHeroSubValue(label: 'Received', value: 'EGP 46,162.70'),
              RqHeroSubValue(label: 'Costs', value: 'EGP 10,499'),
            ],
          ),
        ),
      );
      expect(find.text('Cash left this month'), findsOneWidget);
      expect(find.text('EGP 35,663.70'), findsOneWidget);
      expect(find.text('EGP 46,162.70'), findsOneWidget);
      expect(find.text('Costs'), findsOneWidget);
    });
  });
}

/// WCAG relative-luminance contrast ratio between two opaque colors.
double _contrastRatio(Color a, Color b) {
  final double la = _luminance(a);
  final double lb = _luminance(b);
  final double hi = la > lb ? la : lb;
  final double lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

double _luminance(Color c) {
  double channel(double v) {
    final double s = v / 255.0;
    return s <= 0.03928 ? s / 12.92 : math.pow((s + 0.055) / 1.055, 2.4) as double;
  }

  return 0.2126 * channel((c.r * 255.0)) +
      0.7152 * channel((c.g * 255.0)) +
      0.0722 * channel((c.b * 255.0));
}
