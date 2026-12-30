import 'package:google_sign_in/google_sign_in.dart' show GoogleSignInExceptionCode;

import '../../domain/entities/provider_failure.dart';

export '../../domain/entities/provider_failure.dart' show googleBuildNotTrusted, googleCancelled;

/// Turns Google's answer into one reason.
///
/// Android reports a build it does not trust as "canceled", with 16 or 28444 in
/// the text. Taken as a real cancel, the button would look dead.
String googleFailureText(GoogleSignInExceptionCode code, String? detail) {
  final String text = detail ?? '';
  if (text.contains('[16]') || text.contains('28444')) return googleBuildNotTrusted;
  return switch (code) {
    GoogleSignInExceptionCode.canceled => googleCancelled,
    GoogleSignInExceptionCode.clientConfigurationError ||
    GoogleSignInExceptionCode.providerConfigurationError =>
      googleBuildNotTrusted,
    _ => 'Google sign-in failed (${code.name}).',
  };
}
