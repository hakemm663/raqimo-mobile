import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/ui/ui.dart';

import '../../support/screens.dart';

void main() {
  testWidgets('Arabic hours follow the page, figures run left to right', (WidgetTester tester) async {
    await tester.pumpWidget(screen(
      const Material(
        child: Column(children: <Widget>[
          RqStatCard(icon: Icons.schedule, label: 'وقت العمل', value: '3 س 15 د'),
          RqStatCard(icon: Icons.percent, label: 'النسبة', value: '+12%'),
        ]),
      ),
      lang: 'ar',
    ));
    expect(tester.widget<Text>(find.text('3 س 15 د')).textDirection, isNull);
    expect(tester.widget<Text>(find.text('+12%')).textDirection, TextDirection.ltr);
  });
}
