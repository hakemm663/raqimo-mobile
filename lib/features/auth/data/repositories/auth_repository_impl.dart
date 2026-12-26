import 'package:fpdart/fpdart.dart';
import 'package:postgrest/postgrest.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException, AuthRetryableFetchException;

import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  const AuthRepositoryImpl(this._remote);

  @override
  Stream<AppUser?> watchAuthState() => _remote.watchAuthState();

  @override
  Future<Either<Failure, AppUser>> signInWithEmail({
    required String email,
    required String password,
  }) =>
      _guard(() => _remote.signInWithEmail(email: email, password: password));

  @override
  Future<Either<Failure, AppUser>> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    required String businessName,
  }) =>
      _guard(
        () => _remote.signUpWithEmail(
          email: email,
          password: password,
          displayName: displayName,
          businessName: businessName,
        ),
      );

  @override
  Future<Either<Failure, Unit>> signInWithGoogle() => _guardUnit(_remote.signInWithGoogle);

  @override
  Future<Either<Failure, Unit>> signInWithApple() => _guardUnit(_remote.signInWithApple);

  @override
  Future<Either<Failure, Unit>> sendPasswordResetEmail(String email) =>
      _guardUnit(() => _remote.sendPasswordResetEmail(email));

  @override
  Future<Either<Failure, Unit>> verifyPasswordResetOtp({
    required String email,
    required String token,
  }) =>
      _guardUnit(() => _remote.verifyPasswordResetOtp(email: email, token: token));

  @override
  Future<Either<Failure, Unit>> updatePassword(String newPassword) =>
      _guardUnit(() => _remote.updatePassword(newPassword));

  @override
  Future<Either<Failure, Unit>> deleteAccount() => _guardUnit(_remote.deleteAccount);

  @override
  Future<Either<Failure, PasswordChange>> changePassword({required String? current, required String next}) async {
    try {
      if (current != null && !await _remote.isMyPassword(current)) return right(PasswordChange.wrongCurrent);
      await _remote.updatePassword(next);
      return right(PasswordChange.done);
    } on AuthException catch (e) {
      final String m = '${e.code} ${e.message}'.toLowerCase();
      if (m.contains('reauth')) return right(PasswordChange.signInAgain);
      if (m.contains('same_password') || m.contains('different')) return right(PasswordChange.sameAsOld);
      return left(authFailure(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> signOutOthers() => _guardUnit(_remote.signOutOthers);

  @override
  Future<Either<Failure, bool>> linkGoogle() async {
    try {
      return right(await _remote.linkGoogle());
    } on AuthException catch (e) {
      return left(authFailure(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> unlinkGoogle() => _guardUnit(_remote.unlinkGoogle);

  /// No answer from the server is about the connection, not about the account.
  static Failure authFailure(AuthException e) =>
      e is AuthRetryableFetchException ? NetworkFailure(debugMessage: e.message) : AuthFailure(debugMessage: e.message);

  @override
  Future<Either<Failure, Unit>> signOut() => _guardUnit(_remote.signOut);

  Future<Either<Failure, AppUser>> _guard(Future<AppUser> Function() action) async {
    try {
      return right(await action());
    } on AuthException catch (e) {
      return left(AuthFailure(debugMessage: e.message));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } on PostgrestException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  Future<Either<Failure, Unit>> _guardUnit(Future<void> Function() action) async {
    try {
      await action();
      return right(unit);
    } on AuthException catch (e) {
      return left(AuthFailure(debugMessage: e.message));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } on PostgrestException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
