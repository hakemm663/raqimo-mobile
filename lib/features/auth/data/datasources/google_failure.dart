import 'package:google_sign_in/google_sign_in.dart' show GoogleSignInExceptionCode;

const String googleCancelled = 'Google sign-in was cancelled.';

/// The package and signing key of this build have no Android OAuth client in
/// the Google project. See "Google sign-in" in docs/RELEASE.md.
const String googleBuildNotTrusted = 'Google does not know the signing key of this build.';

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
