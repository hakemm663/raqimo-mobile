import 'dart:io';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/api/backend_api_client.dart';
import '../../../../core/config/google_auth_config.dart';
import '../models/app_user_model.dart';
import 'google_failure.dart';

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
      if (e.message == googleCancelled) return false;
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

  static const List<String> _googleScopes = <String>['email', 'profile'];

  /// google_sign_in must be set up once in the life of the app.
  static Future<void>? _googleReady;

  static Future<void> _prepareGoogle() => _googleReady ??= GoogleSignIn.instance
          .initialize(
        // Only iPhones name their own client. Android is recognised by its package
        // and signing key, and any client ID here would leave it without a token.
        clientId: Platform.isIOS ? GoogleAuthConfig.iosClientId : null,
        serverClientId: GoogleAuthConfig.serverClientId,
      )
          .onError((Object e, StackTrace s) {
        _googleReady = null;
        return Future<void>.error(e, s);
      });

  /// The phone's own account picker, no browser. The nonce is not sent, so
  /// Supabase's Google provider has "Skip nonce checks" on.
  Future<({String idToken, String? accessToken})> _googleTokens() async {
    try {
      await _prepareGoogle();
      // Without this the last account is taken and the picker never opens.
      await GoogleSignIn.instance.signOut();
      final GoogleSignInAccount account = await GoogleSignIn.instance.authenticate(scopeHint: _googleScopes);
      final String? idToken = account.authentication.idToken;
      if (idToken == null) throw const AuthException(googleBuildNotTrusted);
      final GoogleSignInClientAuthorization? access =
          await account.authorizationClient.authorizationForScopes(_googleScopes);
      return (idToken: idToken, accessToken: access?.accessToken);
    } on GoogleSignInException catch (e) {
      throw AuthException(googleFailureText(e.code, e.description));
    }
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
    final String hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

    try {
      final AuthorizationCredentialAppleID credential = await SignInWithApple.getAppleIDCredential(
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
    await _client.auth
        .updateUser(UserAttributes(password: newPassword, data: <String, dynamic>{'must_change_password': false}));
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
