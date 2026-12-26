import 'dart:io';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/api/backend_api_client.dart';
import '../../../../core/config/google_auth_config.dart';
import '../models/app_user_model.dart';

abstract interface class AuthRemoteDataSource {
  Stream<AppUserModel?> watchAuthState();

  Future<AppUserModel> signInWithEmail({required String email, required String password});

  Future<AppUserModel> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    required String businessName,
  });

  Future<void> signInWithGoogle();

  /// Runs the native Apple ID sign-in flow and exchanges the resulting
  /// identity token + raw nonce for a Supabase session. Available on iOS 13+
  /// / macOS 10.15+; check [SignInWithApple.isAvailable] before calling.
  /// On success the new session arrives via [watchAuthState].
  Future<void> signInWithApple();

  /// Sends the password-recovery email. The project's recovery email
  /// template embeds a numeric OTP (`{{ .Token }}`), so the user gets a
  /// code to type — not just a magic link.
  Future<void> sendPasswordResetEmail(String email);

  /// Verifies the recovery [token] for [email]. On success a recovery
  /// session is established (used by [updatePassword]). Throws on a wrong
  /// or expired code — the single-use token is consumed here.
  Future<void> verifyPasswordResetOtp({required String email, required String token});

  /// Sets [newPassword] on the currently authenticated (recovery) session.
  Future<void> updatePassword(String newPassword);

  /// Permanently deletes the signed-in account and every business it owns
  /// (`DELETE /me` — runs the backend's `delete_own_account` RPC), then signs
  /// out locally so the router redirects to sign-in. Irreversible.
  Future<void> deleteAccount();

  Future<void> signOut();

  /// Whether [password] is the one of the signed-in account.
  Future<bool> isMyPassword(String password);
  Future<void> signOutOthers();
  Future<bool> linkGoogle();
  Future<void> unlinkGoogle();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient _client;
  final BackendApiClient _api;
  const AuthRemoteDataSourceImpl(this._client, this._api);

  static const String _cancelled = 'Google sign-in was cancelled.';

  @override
  Future<bool> isMyPassword(String password) async {
    try {
      // The same account signs in again, so nothing the app shows changes.
      await _client.auth.signInWithPassword(email: _client.auth.currentUser?.email, password: password);
      return true;
    } on AuthApiException catch (e) {
      if (e.code == 'invalid_credentials' || e.message.toLowerCase().contains('invalid login')) return false;
      rethrow;
    }
  }

  @override
  Future<void> signOutOthers() => _client.auth.signOut(scope: SignOutScope.others);

  @override
  Future<bool> linkGoogle() async {
    final ({String idToken, String? accessToken}) google;
    try {
      google = await _googleTokens();
    } on AuthException catch (e) {
      if (e.message == _cancelled) return false;
      rethrow;
    }
    await _client.auth.linkIdentityWithIdToken(
      provider: OAuthProvider.google,
      idToken: google.idToken,
      accessToken: google.accessToken,
    );
    return true;
  }

  @override
  Future<void> unlinkGoogle() async {
    final List<UserIdentity> all = await _client.auth.getUserIdentities();
    final UserIdentity? google = all.where((UserIdentity i) => i.provider == 'google').firstOrNull;
    if (google != null) await _client.auth.unlinkIdentity(google);
    // Brings the new list of sign-in methods into the session.
    await _client.auth.refreshSession();
  }


  @override
  Stream<AppUserModel?> watchAuthState() {
    return _client.auth.onAuthStateChange.map((AuthState data) {
      final User? user = data.session?.user;
      return user == null ? null : AppUserModel.fromSupabaseUser(user);
    });
  }

  @override
  Future<AppUserModel> signInWithEmail({required String email, required String password}) async {
    final AuthResponse response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    final User? user = response.user;
    if (user == null) {
      throw const AuthException('Sign-in did not return a user.');
    }
    return AppUserModel.fromSupabaseUser(user);
  }

  @override
  Future<AppUserModel> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    required String businessName,
  }) async {
    final AuthResponse response = await _client.auth.signUp(
      email: email,
      password: password,
      // Read by the `handle_new_user_business` trigger on auth.users
      // (see supabase/schema.sql) — NOT inserted from here. A
      // client-side insert right after signUp only works if a session
      // already exists, which isn't guaranteed when email confirmation
      // is on; the trigger fires server-side regardless.
      data: <String, dynamic>{
        'display_name': displayName,
        'business_name': businessName,
      },
    );
    final User? user = response.user;
    if (user == null) {
      throw const AuthException('Sign-up did not return a user.');
    }

    return AppUserModel.fromSupabaseUser(user);
  }

  @override
  Future<void> signInWithGoogle() async {
    final ({String idToken, String? accessToken}) google = await _googleTokens();
    await _client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: google.idToken,
      accessToken: google.accessToken,
    );
  }

  Future<({String idToken, String? accessToken})> _googleTokens() async {
    // Native account picker → exchange Google's ID token for a Supabase
    // session IN the app (no browser, so it never lands on the website).
    // `clientId` is the iOS OAuth client; `serverClientId` is the web client
    // whose audience Supabase trusts. iOS can't supply a nonce via this
    // package, so the Supabase Google provider must have "Skip nonce checks"
    // enabled. The new session then flows through watchAuthState.
    // `clientId` is ONLY for iOS (the iOS OAuth client). On Android it MUST be
    // null — passing an iOS/any clientId there makes Google return a null
    // idToken ("could not sign in"). Android identifies the app by its package
    // + signing SHA registered on the Android OAuth client; only serverClientId
    // (the Web client, whose audience Supabase trusts) is needed on both.
    final GoogleSignIn googleSignIn = GoogleSignIn(
      clientId: Platform.isIOS ? GoogleAuthConfig.iosClientId : null,
      serverClientId: GoogleAuthConfig.serverClientId,
    );

    try {
      // Start from a clean slate so the account chooser always shows.
      await googleSignIn.signOut();

      final GoogleSignInAccount? account = await googleSignIn.signIn();
      if (account == null) {
        // User dismissed the picker.
        throw const AuthException(_cancelled);
      }

      final GoogleSignInAuthentication auth = await account.authentication;
      final String? idToken = auth.idToken;
      if (idToken == null) {
        // No token despite a chosen account → the app isn't recognised by the
        // Google project: usually a missing Android OAuth client or a signing
        // SHA-1 that isn't registered on it.
        throw const AuthException(
          'Google returned no ID token — the app\'s signing key (SHA-1) is '
          'likely not registered on the Android OAuth client.',
        );
      }

      return (idToken: idToken, accessToken: auth.accessToken);
    } on PlatformException catch (e) {
      // Translate Play-services failure codes into a concrete reason the tester
      // can read on-device (no debugger). This turns the old opaque "could not
      // sign in" into an actionable diagnosis.
      throw AuthException(_googleSignInError(e));
    }
  }

  /// Maps a native `google_sign_in` [PlatformException] to a specific reason.
  /// Play-services surfaces its `ApiException` status code inside `message`
  /// (e.g. "...ApiException: 10:"), which pinpoints the misconfiguration.
  static String _googleSignInError(PlatformException e) {
    final String detail = (e.message ?? '').trim();
    bool has(String code) => detail.contains('$code:') || detail.contains(code);

    if (e.code == 'sign_in_canceled' || e.code == 'canceled') {
      return _cancelled;
    }
    if (e.code == 'network_error' || has('7')) {
      return 'Network error during Google sign-in. Check your connection and retry.';
    }
    if (has('DEVELOPER_ERROR') || has('10')) {
      // The #1 cause of "Continue with Google" failing on a distributed build.
      return "Google rejected this build (error 10): the installed app's "
          'SHA-1 signing fingerprint is not registered on an Android OAuth '
          'client in the Google project. Add the fingerprint and retry.';
    }
    if (has('12500')) {
      return 'Google sign-in could not be configured (error 12500): check the '
          'OAuth consent screen / Android client setup.';
    }
    return 'Google sign-in failed (${e.code}'
        '${detail.isEmpty ? '' : ': $detail'}).';
  }

  @override
  Future<void> signInWithApple() async {
    // Apple Sign-In is only available on Apple platforms (iOS 13+ / macOS 10.15+).
    // The presentation layer gates the button to iOS-only, but guard here as a
    // safety net for any unexpected call path.
    if (!await SignInWithApple.isAvailable()) {
      throw const AuthException(
        'Sign in with Apple is not available on this platform.',
      );
    }

    // Generate a cryptographically secure nonce; pass its SHA-256 hash to
    // Apple so the resulting ID token is bound to this specific request
    // (anti-replay). Supabase receives the RAW nonce to verify the binding.
    final String rawNonce = generateNonce();
    final String hashedNonce =
        sha256.convert(utf8.encode(rawNonce)).toString();

    try {
      final AuthorizationCredentialAppleID credential =
          await SignInWithApple.getAppleIDCredential(
        scopes: <AppleIDAuthorizationScopes>[
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );

      final String? idToken = credential.identityToken;
      if (idToken == null) {
        throw const AuthException(
          'Apple sign-in failed: no identity token returned. '
          'Check the Apple Sign-In capability and entitlement.',
        );
      }

      await _client.auth.signInWithIdToken(
        provider: OAuthProvider.apple,
        idToken: idToken,
        nonce: rawNonce,
      );
    } on AuthException {
      rethrow;
    } on SignInWithAppleAuthorizationException catch (e) {
      throw AuthException(
        e.code == AuthorizationErrorCode.canceled
            ? 'Apple sign-in was cancelled.'
            : 'Apple sign-in failed (${e.code.name}).',
      );
    }
    // Any other platform exception propagates to the repository guard
    // (AuthRepositoryImpl._guardUnit) as UnknownFailure.
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return _client.auth.resetPasswordForEmail(email);
  }

  @override
  Future<void> verifyPasswordResetOtp({required String email, required String token}) async {
    await _client.auth.verifyOTP(
      type: OtpType.recovery,
      email: email,
      token: token,
    );
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    // Also clears the "temporary password" flag set when an employer created the account.
    await _client.auth.updateUser(UserAttributes(password: newPassword, data: <String, dynamic>{'must_change_password': false}));
  }

  @override
  Future<void> deleteAccount() async {
    // Backend deletes the auth user + owned businesses under the caller's JWT.
    await _api.delete('/me');
    // Drop the now-orphaned local session so watchAuthState emits null and the
    // router redirects to sign-in (mirrors the sign-out flow).
    await _client.auth.signOut();
  }

  @override
  Future<void> signOut() => _client.auth.signOut();
}
