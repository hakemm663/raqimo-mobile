/// Google OAuth client IDs for native Google Sign-In.
///
/// A Google OAuth *client ID* is public (it ships in the app binary and the
/// iOS GoogleService-Info.plist), so it is not a secret like the Supabase
/// service key. Both are still `--dart-define`-overridable so dev/staging can
/// point elsewhere without a code change.
///
/// Two clients are involved:
///   • serverClientId — the **Web** OAuth client. Passed as `serverClientId`
///     so the ID token's audience is one Supabase trusts. This is the client
///     configured on Supabase's Google provider and used by the web app.
///   • iosClientId    — the **iOS** OAuth client. Passed as `clientId` on iOS.
///     Its reversed form (`com.googleusercontent.apps.<id>`) is registered as
///     a URL scheme in ios/Runner/Info.plist.
///
/// Supabase requirement: because `google_sign_in` cannot supply a nonce on
/// iOS, the Google provider must have **"Skip nonce checks"** enabled, and
/// both client IDs must be listed in its "Authorized Client IDs".
abstract final class GoogleAuthConfig {
  /// Web OAuth client ID (the one set on Supabase's Google provider).
  static const String serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '328141579622-khfnhg8ndffin6q5c2clkamqo3rlnkc0.apps.googleusercontent.com',
  );

  /// iOS OAuth client ID (also needs its reversed scheme in Info.plist).
  static const String iosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
    defaultValue:
        '328141579622-t5q8egfsgmbm2icgqvb8hbt4polu7p1u.apps.googleusercontent.com',
  );
}
