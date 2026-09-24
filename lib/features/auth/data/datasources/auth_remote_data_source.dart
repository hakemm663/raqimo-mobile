import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

  /// Sends the password-recovery email. The project's recovery email
  /// template embeds a numeric OTP (`{{ .Token }}`), so the user gets a
  /// code to type — not just a magic link.
  Future<void> sendPasswordResetEmail(String email);

  /// Verifies the recovery [token] for [email] and, in the recovery
  /// session it establishes, sets [newPassword]. Single call so the
  /// single-use OTP is consumed exactly once, at the moment the new
  /// password is submitted.
  Future<void> confirmPasswordReset({
    required String email,
    required String token,
    required String newPassword,
  });

  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient _client;
  const AuthRemoteDataSourceImpl(this._client);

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
    // Native account picker (no browser round-trip, so it never bounces to
    // the web app), then exchange Google's ID token for a Supabase session.
    // On iOS `clientId` is the iOS OAuth client; `serverClientId` is the
    // web client whose audience Supabase trusts.
    final GoogleSignIn googleSignIn = GoogleSignIn(
      clientId: GoogleAuthConfig.iosClientId.isEmpty ? null : GoogleAuthConfig.iosClientId,
      serverClientId:
          GoogleAuthConfig.serverClientId.isEmpty ? null : GoogleAuthConfig.serverClientId,
    );

    final GoogleSignInAccount? account = await googleSignIn.signIn();
    if (account == null) {
      // User dismissed the picker — surface as a clean, expected cancel.
      throw const AuthException('Google sign-in was cancelled.');
    }

    final GoogleSignInAuthentication auth = await account.authentication;
    final String? idToken = auth.idToken;
    if (idToken == null) {
      throw const AuthException(
        'Google sign-in failed: no ID token returned. '
        'Check the serverClientId / OAuth client configuration.',
      );
    }

    await _client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: auth.accessToken,
    );
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return _client.auth.resetPasswordForEmail(email);
  }

  @override
  Future<void> confirmPasswordReset({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    await _client.auth.verifyOTP(
      type: OtpType.recovery,
      email: email,
      token: token,
    );
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  @override
  Future<void> signOut() => _client.auth.signOut();
}
