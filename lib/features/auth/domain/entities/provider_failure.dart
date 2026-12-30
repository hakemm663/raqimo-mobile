import '../../../../core/error/failures.dart';

/// Google's answers that the screens must tell apart. They travel as the
/// `debugMessage` of an [AuthFailure].
const String googleCancelled = 'Google sign-in was cancelled.';

/// The package and signing key of this build have no Android OAuth client in
/// the Google project. See "Google sign-in" in docs/RELEASE.md.
const String googleBuildNotTrusted = 'Google does not know the signing key of this build.';

/// Why signing in with Google or Apple did not work, for the screen to put in
/// its own words. The email and password fields are not to blame.
abstract final class ProviderError {
  static const String google = '_provider:google_unavailable';
  static const String googleBuild = '_provider:google_build';
  static const String apple = '_provider:apple_unavailable';

  static bool contains(String message) => message.startsWith('_provider:');

  /// Null when the person closed the account picker: nothing went wrong.
  static String? ofGoogle(Failure f) {
    final String why = f is AuthFailure ? f.debugMessage ?? '' : '';
    if (why.toLowerCase().contains('cancelled')) return null;
    return why == googleBuildNotTrusted ? googleBuild : google;
  }
}
