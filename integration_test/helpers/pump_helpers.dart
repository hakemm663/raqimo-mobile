// integration_test/helpers/pump_helpers.dart
//
// Shared utilities for integration tests.
// Imported by all test files in integration_test/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps frames until [finder] is non-empty or [timeout] elapses.
/// Throws [TestFailure] with a clear message if not found.
Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 15),
  Duration interval = const Duration(milliseconds: 300),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(interval);
    if (finder.evaluate().isNotEmpty) return;
  }
  throw TestFailure(
    'pumpUntilFound: $finder not found within ${timeout.inSeconds}s',
  );
}

/// Pumps until [finder] disappears, or [timeout] elapses.
Future<void> pumpUntilGone(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 15),
  Duration interval = const Duration(milliseconds: 300),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(interval);
    if (finder.evaluate().isEmpty) return;
  }
  throw TestFailure(
    'pumpUntilGone: $finder still present after ${timeout.inSeconds}s',
  );
}

/// Waits for settle, then pumps [extra] more time to let animations finish.
Future<void> pumpSettle(
  WidgetTester tester, {
  Duration extra = const Duration(milliseconds: 500),
}) async {
  try {
    await tester.pumpAndSettle(extra);
  } on Exception {
    // pumpAndSettle can throw if there are pending timers; pump manually instead
    await tester.pump(extra);
  }
}

/// Enters [text] into the first visible [TextField] matching [label].
/// Looks for a widget whose label or hint contains [label] text.
Future<void> enterTextByLabel(
  WidgetTester tester,
  String label,
  String text,
) async {
  final field = find.ancestor(
    of: find.text(label),
    matching: find.byType(EditableText),
  );
  if (field.evaluate().isEmpty) {
    // Fallback: find by hint text
    final hint = find.widgetWithText(TextField, label);
    await tester.enterText(hint, text);
    return;
  }
  await tester.enterText(field.first, text);
}
