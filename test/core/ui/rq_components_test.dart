import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/core/ui/ui.dart';

/// Pumps [child] inside the real app theme, with a chosen brightness, text
/// direction and text-scale factor, in a bounded viewport.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool dark = true,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1.0,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: dark ? AppTheme.dark : AppTheme.light,
      home: Builder(
        builder: (BuildContext context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: Directionality(
            textDirection: direction,
            child: Scaffold(body: Center(child: child)),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('RqButton', () {
    testWidgets('renders label and fires onPressed', (WidgetTester tester) async {
      int taps = 0;
      await _pump(tester, RqButton.primary(label: 'Save', onPressed: () => taps++));
      expect(find.text('Save'), findsOneWidget);
      await tester.tap(find.text('Save'));
      expect(taps, 1);
    });

    testWidgets('loading disables the tap', (WidgetTester tester) async {
      int taps = 0;
      await _pump(
        tester,
        RqButton.primary(label: 'Save', onPressed: () => taps++, loading: true),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(RqButton));
      expect(taps, 0);
    });

    testWidgets('null onPressed yields a non-tappable button', (WidgetTester tester) async {
      await _pump(tester, const RqButton(label: 'Off', onPressed: null));
      final InkWell inkWell = tester.widget(
        find.descendant(of: find.byType(RqButton), matching: find.byType(InkWell)),
      );
      expect(inkWell.onTap, isNull);
    });

    testWidgets('meets a 48dp minimum touch target', (WidgetTester tester) async {
      await _pump(tester, RqButton.primary(label: 'Tap', onPressed: () {}));
      final Size size = tester.getSize(find.byType(RqButton));
      expect(size.height, greaterThanOrEqualTo(48));
    });
  });

  testWidgets('RqCard fires onTap', (WidgetTester tester) async {
    int taps = 0;
    await _pump(
      tester,
      RqCard(onTap: () => taps++, child: const Text('Body')),
    );
    await tester.tap(find.text('Body'));
    expect(taps, 1);
  });

  testWidgets('RqStatCard shows value and trend', (WidgetTester tester) async {
    await _pump(
      tester,
      const RqStatCard(
        label: 'Money in',
        value: '12,500 EGP',
        trend: RqTrend(label: '+12%', direction: RqTrendDirection.up),
      ),
    );
    expect(find.text('Money in'), findsOneWidget);
    expect(find.text('12,500 EGP'), findsOneWidget);
    expect(find.text('+12%'), findsOneWidget);
  });

  testWidgets('RqListRow fires onTap and shows subtitle', (WidgetTester tester) async {
    int taps = 0;
    await _pump(
      tester,
      RqListRow(title: 'Invoice', subtitle: 'Due', onTap: () => taps++),
    );
    expect(find.text('Due'), findsOneWidget);
    await tester.tap(find.text('Invoice'));
    expect(taps, 1);
  });

  testWidgets('RqChip toggles via onTap', (WidgetTester tester) async {
    int taps = 0;
    await _pump(tester, RqChip(label: 'Paid', onTap: () => taps++));
    await tester.tap(find.text('Paid'));
    expect(taps, 1);
  });

  testWidgets('RqField shows label, hint and error', (WidgetTester tester) async {
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);
    await _pump(
      tester,
      RqField(
        controller: controller,
        label: 'Name',
        hint: 'Type here',
        errorText: 'Required',
      ),
    );
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Type here'), findsOneWidget);
    expect(find.text('Required'), findsOneWidget);
  });

  testWidgets('RqSkeleton renders without exception', (WidgetTester tester) async {
    await _pump(tester, const RqSkeleton.line(width: 120));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox()); // dispose controller cleanly
  });

  testWidgets('RqEmptyState shows copy and action', (WidgetTester tester) async {
    int taps = 0;
    await _pump(
      tester,
      RqEmptyState(
        title: 'No invoices',
        message: 'Create one',
        actionLabel: 'New',
        onAction: () => taps++,
      ),
    );
    expect(find.text('No invoices'), findsOneWidget);
    await tester.tap(find.text('New'));
    expect(taps, 1);
  });

  testWidgets('RqErrorState retry fires; offline variant renders', (WidgetTester tester) async {
    int retries = 0;
    await _pump(
      tester,
      RqErrorState(title: 'Failed', retryLabel: 'Retry', onRetry: () => retries++),
    );
    await tester.tap(find.text('Retry'));
    expect(retries, 1);

    await _pump(
      tester,
      const RqErrorState.offline(title: 'Offline', message: 'No connection'),
    );
    expect(find.text('Offline'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
  });

  group('RTL + large text', () {
    final List<(String, Widget)> samples = <(String, Widget)>[
      ('RqButton', RqButton.primary(label: 'احفظ الفاتورة الآن', onPressed: () {})),
      (
        'RqStatCard',
        const RqStatCard(
          label: 'إجمالي الدخل هذا الشهر',
          value: '12,500 ج.م',
          trend: RqTrend(label: '+12%', direction: RqTrendDirection.up),
        ),
      ),
      (
        'RqListRow',
        RqListRow(
          title: 'فاتورة رقم 1024 لعميل مهم جداً',
          subtitle: 'مستحقة خلال ثلاثة أيام',
          trailingText: '2,000 ج.م',
          onTap: () {},
        ),
      ),
      ('RqChip', RqChip(label: 'المدفوعة', selected: true, onTap: () {})),
      (
        'RqEmptyState',
        const RqEmptyState(
          title: 'لا توجد فواتير بعد',
          message: 'أنشئ أول فاتورة لك للبدء في تتبع دخلك',
        ),
      ),
    ];

    for (final (String name, Widget widget) in samples) {
      testWidgets('$name renders RTL at 2x text scale without overflow',
          (WidgetTester tester) async {
        await _pump(
          tester,
          SizedBox(width: 320, child: widget),
          direction: TextDirection.rtl,
          textScale: 2.0,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
