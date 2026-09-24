/// Google Sign-In client IDs.
///
/// A Google OAuth *client ID* is public — it ships inside the app binary and
/// the iOS GoogleService-Info.plist — so it is not a secret like the Supabase
/// service key. It is still exposed as a `--dart-define` override (defaulting
/// to the live Raqimo web client) so staging/dev can point elsewhere without a
/// code change, mirroring [SupabaseConfig].
///
/// Two distinct IDs are involved in the native flow:
///   • serverClientId — the **Web** OAuth client. Used as `serverClientId` so
///     Google returns an ID token whose audience Supabase accepts, and it is
///     the client ID configured on Supabase's Google provider. Required on
///     Android (there is no Android-specific ID in the token audience).
///   • iosClientId    — the **iOS** OAuth client. Used as `clientId` on iOS.
///     Its reversed form (`com.googleusercontent.apps.<id>`) must ALSO be added
///     to ios/Runner/Info.plist as a CFBundleURLTypes scheme, or the iOS
///     account picker cannot return to the app. Leave empty until the iOS
///     client exists in Google Cloud.
abstract final class GoogleAuthConfig {
  /// Web OAuth client ID (the one set on Supabase's Google provider).
  static const String serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '328141579622-khfnhg8ndffin6q5c2clkamqo3rlnkc0.apps.googleusercontent.com',
  );

  /// iOS OAuth client ID. Empty until the iOS client is created; on iOS the
  /// native picker needs this plus its reversed scheme in Info.plist.
  static const String iosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );

  static bool get hasServerClientId => serverClientId.isNotEmpty;
}
