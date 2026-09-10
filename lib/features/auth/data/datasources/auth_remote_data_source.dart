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

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();
}

/// NOTE: the OAuth deep link (`redirectTo`) and the `businesses` insert
/// below assume the schema in supabase/schema.sql and the URL scheme
/// documented in README.md ("Google sign-in"). Verify method names
/// against whatever supabase_flutter version `flutter pub get` actually
/// resolves — this was written without pub.dev access to double check
/// the exact current API surface.
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient _client;
  const AuthRemoteDataSourceImpl(this._client);

  static const String _googleRedirectUrl = 'io.supabase.raqimo://login-callback/';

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
  Future<void> signOut() => _client.auth.signOut();
}
