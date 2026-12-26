import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/router/page_transition.dart';

Future<Page<void>> _pageFor(WidgetTester tester, TargetPlatform platform) async {
  late Page<void> page;
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(platform: platform),
      home: Builder(
        builder: (BuildContext context) {
          page = platformPage<void>(
            context: context,
            key: const ValueKey<String>('k'),
            child: const SizedBox.shrink(),
          );
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return page;
}

void main() {
  testWidgets('iOS gets a CupertinoPage (swipe-back)', (WidgetTester tester) async {
    expect(await _pageFor(tester, TargetPlatform.iOS), isA<CupertinoPage<void>>());
  });

  testWidgets('Android gets a MaterialPage (theme transitions)', (WidgetTester tester) async {
    expect(await _pageFor(tester, TargetPlatform.android), isA<MaterialPage<void>>());
  });
}
