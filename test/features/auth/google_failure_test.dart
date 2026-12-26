import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:raqimo/features/auth/data/datasources/google_failure.dart';

void main() {
  test('closing the account picker is a cancel', () {
    expect(
      googleFailureText(GoogleSignInExceptionCode.canceled, 'activity is cancelled by the user.'),
      googleCancelled,
    );
  });

  test('a build Google does not trust is never silent, though Android calls it a cancel', () {
    for (final String detail in <String>['[16] Account reauth failed.', '[28444] Developer console is not set up']) {
      expect(googleFailureText(GoogleSignInExceptionCode.canceled, detail), googleBuildNotTrusted);
    }
    expect(googleFailureText(GoogleSignInExceptionCode.clientConfigurationError, null), googleBuildNotTrusted);
  });

  test('other failures keep their code for the crash report', () {
    expect(googleFailureText(GoogleSignInExceptionCode.uiUnavailable, null), contains('uiUnavailable'));
  });
}
