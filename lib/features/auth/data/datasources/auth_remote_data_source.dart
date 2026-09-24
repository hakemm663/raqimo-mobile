import 'package:supabase_flutter/supabase_flutter.dart';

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

  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient _client;
  const AuthRemoteDataSourceImpl(this._client);

  /// Deep link Supabase redirects back to after Google auth. Registered as a
  /// URL scheme in ios/Runner/Info.plist and android AndroidManifest.xml, and
  /// MUST be in Supabase Auth → URL Configuration → Redirect URLs, or Supabase
  /// falls back to the Site URL (the website) instead of returning to the app.
  static const String _googleRedirectUrl = 'com.raqimo.app://login-callback/';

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
    // Supabase OAuth (PKCE) — the exact flow the web app uses: open Google in
    // a browser, then Supabase redirects to [_googleRedirectUrl], which the OS
    // routes back into the app; supabase_flutter's deep-link handler completes
    // the session. No native SDK, so no id_token nonce mismatch. The new
    // session arrives via watchAuthState, not this call's return value.
    await _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: _googleRedirectUrl,
    );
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
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  @override
  Future<void> signOut() => _client.auth.signOut();
}
