import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/widgets/load_error.dart';

import '../../support/screens.dart';

/// #51: "Couldn't load" with a Retry that can never work.
void main() {
  Future<void> open(WidgetTester tester, Failure f, {String lang = 'en'}) async {
    final GoRouter router = GoRouter(routes: <RouteBase>[
      GoRoute(path: '/', builder: (_, __) => const Scaffold(body: Text('before'))),
      GoRoute(
        path: '/page',
        builder: (_, __) => Scaffold(body: LoadErrorState(title: 'No orders', failure: f, onRetry: () {})),
      ),
    ]);
    await tester.pumpWidget(routedScreen(router, lang: lang));
    unawaited(router.push('/page'));
    await tester.pumpAndSettle();
  }

  testWidgets('a tool of another type of business has a way back and no Retry', (WidgetTester tester) async {
    await open(tester, const ServerFailure(code: 'module_not_for_type', userMessage: 'This tool is not…'));
    expect(find.text("Your business doesn't use this"), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    await tester.tap(find.text('Go back'));
    await tester.pumpAndSettle();
    expect(find.text('before'), findsOneWidget);
  });

  testWidgets('and says it in Arabic', (WidgetTester tester) async {
    await open(tester, const ServerFailure(code: 'module_not_for_type'), lang: 'ar');
    expect(find.text('نشاطك لا يستخدم هذا'), findsOneWidget);
  });

  testWidgets('a dropped line can be tried again', (WidgetTester tester) async {
    await open(tester, const NetworkFailure());
    expect(find.text('Retry'), findsOneWidget);
  });
}
