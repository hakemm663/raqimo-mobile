import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/app_user.dart';

/// How changing the password ended, when nothing broke on the way.
enum PasswordChange { done, wrongCurrent, sameAsOld, signInAgain }

abstract interface class AuthRepository {
  /// Emits the current user on every auth change (sign in/out, token
  /// refresh), and `null` when signed out. The root [AuthCubit]
  /// subscribes to this — it is the single source of truth the router's
  /// redirect logic keys off.
  Stream<AppUser?> watchAuthState();

  Future<Either<Failure, AppUser>> signInWithEmail({
    required String email,
    required String password,
  });

  /// Creates the auth user; the owner's `businesses` row is created
  /// server-side by a trigger on `auth.users` (see
  /// `handle_new_user_business` in supabase/schema.sql) so it doesn't
  /// depend on an active client session existing yet at signup time.
  Future<Either<Failure, AppUser>> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    required String businessName,
  });

  /// Runs the native Google account picker and exchanges the resulting
  /// ID token for a Supabase session; on success the new session arrives
  /// via [watchAuthState], not this call's return value.
  Future<Either<Failure, Unit>> signInWithGoogle();

  /// Runs the native Apple ID sign-in flow and exchanges the identity token +
  /// nonce for a Supabase session; on success the new session arrives via
  /// [watchAuthState]. iOS-only (guarded platform-side by the data source).
  Future<Either<Failure, Unit>> signInWithApple();

  /// Sends a password-recovery email containing a numeric OTP.
  Future<Either<Failure, Unit>> sendPasswordResetEmail(String email);

  /// Verifies the emailed recovery [token]; establishes a recovery session
  /// on success, or returns a failure for a wrong/expired code.
  Future<Either<Failure, Unit>> verifyPasswordResetOtp({
    required String email,
    required String token,
  });

  /// Sets [newPassword] on the active (recovery) session.
  Future<Either<Failure, Unit>> updatePassword(String newPassword);

  /// Permanently deletes the signed-in account and every business it owns,
  /// then signs out locally. Irreversible — see [AuthRemoteDataSource.deleteAccount].
  Future<Either<Failure, Unit>> deleteAccount();

  /// Changes the password of the signed-in person. [current] proves it is
  /// them; null when they only ever signed in with Google.
  Future<Either<Failure, PasswordChange>> changePassword({required String? current, required String next});

  /// Ends every session but this one.
  Future<Either<Failure, Unit>> signOutOthers();

  /// Adds Google as a way to sign in to this same account. False when the
  /// person closed the Google window.
  Future<Either<Failure, bool>> linkGoogle();
  Future<Either<Failure, Unit>> unlinkGoogle();

  Future<Either<Failure, Unit>> signOut();
}
