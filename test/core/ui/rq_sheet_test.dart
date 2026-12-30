import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/core/utils/text_direction.dart';

import '../../support/screens.dart';

void main() {
  Future<void> open(WidgetTester tester, {required int rows, bool dismissible = true}) async {
    phone(tester);
    await tester.pumpWidget(screen(Builder(
      builder: (BuildContext context) => Scaffold(
        body: TextButton(
          onPressed: () => RqSheet.show<void>(
            context: context,
            title: 'Sheet',
            isDismissible: dismissible,
            builder: (_) => Column(children: <Widget>[
              for (int i = 0; i < rows; i++) SizedBox(height: 60, child: Text('row $i')),
            ]),
          ),
          child: const Text('open'),
        ),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Sheet'), findsOneWidget);
  }

  Future<void> drag(WidgetTester tester, String? on, double by) async {
    await tester.timedDrag(on == null ? find.byType(SingleChildScrollView) : find.text(on), Offset(0, by),
        const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  final TargetPlatformVariant phones =
      const TargetPlatformVariant(<TargetPlatform>{TargetPlatform.iOS, TargetPlatform.android});

  testWidgets('dragging the top or short content down closes the sheet', (WidgetTester tester) async {
    await open(tester, rows: 5);
    await drag(tester, 'Sheet', 400);
    expect(find.text('Sheet'), findsNothing);
    await open(tester, rows: 5);
    await drag(tester, 'row 1', 400);
    expect(find.text('Sheet'), findsNothing);
  }, variant: phones);

  testWidgets('long content scrolls, and closes when pulled from its top', (WidgetTester tester) async {
    await open(tester, rows: 40);
    await drag(tester, null, -200);
    await drag(tester, null, 600);
    expect(find.text('Sheet'), findsOneWidget, reason: 'it only scrolled back');
    await drag(tester, null, 30);
    expect(find.text('Sheet'), findsOneWidget, reason: 'a small pull springs back');
    await drag(tester, null, 300);
    expect(find.text('Sheet'), findsNothing);
  }, variant: phones);

  testWidgets('a sheet that must be answered stays', (WidgetTester tester) async {
    await open(tester, rows: 40, dismissible: false);
    await drag(tester, 'Sheet', 400);
    await drag(tester, 'row 2', 400);
    expect(find.text('Sheet'), findsOneWidget);
  }, variant: phones);

  test('a post is laid out the way its language is read', () {
    expect(directionOf('جرد بسيط بورقة وقلم:\n1️⃣ ابدأ برف واحد #raqimo'), TextDirection.rtl);
    expect(directionOf('Winter offer, 20% off'), TextDirection.ltr);
  });
}
