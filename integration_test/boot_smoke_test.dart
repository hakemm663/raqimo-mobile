// integration_test/boot_smoke_test.dart
//
// Boot and sign-in screen smoke tests.
//
// These tests do NOT require a live backend or test credentials — they only
// exercise client-side behaviour (app boot, sign-in screen rendering, form
// validation messages, navigation to forgot-password).
//
// HOW TO RUN:
//   flutter test integration_test/boot_smoke_test.dart \
//     --dart-define-from-file=dart_defines.json \
//     -d <device-id-or-emulator>
//
// All tests in this file pass without TEST_EMAIL / TEST_PASSWORD.
// ---------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:raqimo/main.dart' as app;

import 'helpers/pump_helpers.dart';

// ── Finders (text-based, not key-based, so no lib/ changes required) ─────────

/// Sign-in screen title hard-coded in sign_in_page.dart
final _signInTitle = find.text('Welcome back');

/// Sign-in button label
final _signInBtn = find.text('Sign in');

/// Email label in AuthTextField
final _emailLabel = find.text('Email');

/// Password label in AuthTextField
final _passwordLabel = find.text('Password');

/// Inline validation errors shown by the Form on empty submit
final _emailError = find.text('Enter a valid email');
final _passwordError = find.text('At least 6 characters');

/// "Forgot password?" TextButton label
final _forgotBtn = find.text('Forgot password?');

// ── Main ─────────────────────────────────────────────────────────────────────

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // =========================================================================
  // Group 1 — App boot
  // =========================================================================
  group('1 · App boot', () {
    testWidgets('1.1 app mounts without throwing', (tester) async {
      await app.main();
      await tester.pump(const Duration(seconds: 3));
      // If main() threw, the test framework would already have failed.
      // We just assert at least one widget is in the tree.
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('1.2 sign-in screen is visible after boot', (tester) async {
      await app.main();
      await pumpUntilFound(
        tester,
        _signInTitle,
        timeout: const Duration(seconds: 20),
      );
      expect(_signInTitle, findsOneWidget);
    });
  });

  // =========================================================================
  // Group 2 — Sign-in screen structure
  // =========================================================================
  group('2 · Sign-in screen renders expected widgets', () {
    setUp(() async {}); // boot happens in each testWidgets body

    testWidgets('2.1 email and password fields are visible', (tester) async {
      await app.main();
      await pumpUntilFound(tester, _signInTitle);

      expect(_emailLabel, findsOneWidget);
      expect(_passwordLabel, findsOneWidget);
    });

    testWidgets('2.2 sign-in button is visible', (tester) async {
      await app.main();
      await pumpUntilFound(tester, _signInBtn);

      expect(_signInBtn, findsOneWidget);
    });

    testWidgets('2.3 "Forgot password?" link is visible', (tester) async {
      await app.main();
      await pumpUntilFound(tester, _forgotBtn);

      expect(_forgotBtn, findsOneWidget);
    });
  });

  // =========================================================================
  // Group 3 — Form validation (client-side, no backend)
  // =========================================================================
  group('3 · Sign-in form validation (client-side)', () {
    testWidgets('3.1 submitting empty form shows email and password errors',
        (tester) async {
      await app.main();
      await pumpUntilFound(tester, _signInBtn);

      // Tap sign-in with empty fields
      await tester.tap(_signInBtn);
      await tester.pumpAndSettle();

      expect(_emailError, findsOneWidget);
      expect(_passwordError, findsOneWidget);
    });

    testWidgets('3.2 invalid email format shows email error', (tester) async {
      await app.main();
      await pumpUntilFound(tester, _signInBtn);

      // Enter a value with no "@"
      await tester.enterText(find.byType(TextField).first, 'notanemail');
      await tester.tap(_signInBtn);
      await tester.pumpAndSettle();

      expect(_emailError, findsOneWidget);
    });

    testWidgets('3.3 password shorter than 6 chars shows password error',
        (tester) async {
      await app.main();
      await pumpUntilFound(tester, _signInBtn);

      final fields = find.byType(TextField);
      await tester.enterText(fields.first, 'valid@email.com');
      await tester.enterText(fields.at(1), '123'); // too short

      await tester.tap(_signInBtn);
      await tester.pumpAndSettle();

      expect(_passwordError, findsOneWidget);
    });

    testWidgets('3.4 valid format passes client-side validation',
        (tester) async {
      await app.main();
      await pumpUntilFound(tester, _signInBtn);

      final fields = find.byType(TextField);
      await tester.enterText(fields.first, 'valid@email.com');
      await tester.enterText(fields.at(1), 'password123');

      await tester.tap(_signInBtn);
      // Allow network call to start (it will fail — no valid creds)
      await tester.pump(const Duration(seconds: 1));

      // Client-side errors should NOT appear — sign-in was submitted
      expect(_emailError, findsNothing);
      expect(_passwordError, findsNothing);
    });
  });

  // =========================================================================
  // Group 4 — Navigation from sign-in screen
  // =========================================================================
  group('4 · Navigation from sign-in', () {
    testWidgets('4.1 tapping "Forgot password?" navigates away from sign-in',
        (tester) async {
      await app.main();
      await pumpUntilFound(tester, _forgotBtn);

      await tester.tap(_forgotBtn);
      await pumpSettle(tester, extra: const Duration(seconds: 2));

      // After navigation, the sign-in title should no longer be visible
      // (we navigated to the forgot-password screen)
      expect(_signInTitle, findsNothing);
    });
  });
}
