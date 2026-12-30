/// Regression tests for fix: Google/Apple sign-in errors must NOT put the
/// email/password fields into an error state; cancellations must stay silent.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/presentation/form_submission_state.dart';
import 'package:raqimo/features/auth/domain/entities/app_user.dart';
import 'package:raqimo/features/auth/domain/entities/provider_failure.dart';
import 'package:raqimo/features/auth/domain/repositories/auth_repository.dart';
import 'package:raqimo/features/auth/domain/usecases/sign_in_with_apple.dart';
import 'package:raqimo/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:raqimo/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:raqimo/features/auth/domain/usecases/sign_up_with_email.dart';
import 'package:raqimo/features/auth/presentation/cubit/sign_in_cubit.dart';
import 'package:raqimo/features/auth/presentation/cubit/sign_up_cubit.dart';

// ---------------------------------------------------------------------------
// Minimal fakes
// ---------------------------------------------------------------------------

class _FakeRepo implements AuthRepository {
  _FakeRepo({required this.googleResult, this.appleResult});
  final Either<Failure, Unit> googleResult;
  final Either<Failure, Unit>? appleResult;

  @override
  Future<Either<Failure, Unit>> signInWithGoogle() async => googleResult;

  @override
  Future<Either<Failure, Unit>> signInWithApple() async =>
      appleResult ?? left(const AuthFailure(debugMessage: 'not configured'));

  // ---- every other method throws: an accidental call surfaces quickly ------
  @override
  Stream<AppUser?> watchAuthState() => throw UnimplementedError();

  @override
  Future<Either<Failure, AppUser>> signInWithEmail({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, AppUser>> signUpWithEmail(
          {required String email,
          required String password,
          required String displayName,
          required String businessName}) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> signOut() => throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> sendPasswordResetEmail(String email) => throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> verifyPasswordResetOtp({required String email, required String token}) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> updatePassword(String newPassword) => throw UnimplementedError();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

SignInCubit _cubit(Either<Failure, Unit> googleResult, {Either<Failure, Unit>? appleResult}) {
  final repo = _FakeRepo(googleResult: googleResult, appleResult: appleResult);
  return SignInCubit(
    SignInWithEmail(repo),
    SignInWithGoogle(repo),
    SignInWithApple(repo),
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('SignInCubit.submitWithGoogle', () {
    test('cancellation → FormIdle (no error shown to user)', () async {
      final c = _cubit(left(const AuthFailure(debugMessage: 'Sign in cancelled by user')));
      await c.submitWithGoogle();
      expect(c.state, isA<FormIdle>());
    });

    test('technical failure → FormFailure with provider sentinel', () async {
      final c = _cubit(left(const AuthFailure(debugMessage: 'Network request failed')));
      await c.submitWithGoogle();
      final state = c.state;
      expect(state, isA<FormFailure>());
      // Sentinel must NOT contain a readable error so the page can show a
      // friendly bilingual message instead of a raw API error string.
      expect((state as FormFailure).message, '_provider:google_unavailable');
    });

    test('a build Google does not know says so, in sign in and in sign up (#16)', () async {
      const Failure f = AuthFailure(debugMessage: googleBuildNotTrusted);
      final SignInCubit c = _cubit(left(f));
      await c.submitWithGoogle();
      expect((c.state as FormFailure).message, ProviderError.googleBuild);

      final _FakeRepo repo = _FakeRepo(googleResult: left(f));
      final SignUpCubit up = SignUpCubit(SignUpWithEmail(repo), SignInWithGoogle(repo));
      await up.submitWithGoogle();
      expect((up.state as FormFailure).message, ProviderError.googleBuild);
    });

    test('closing the account picker is silent in sign up too', () async {
      final _FakeRepo repo = _FakeRepo(googleResult: left(const AuthFailure(debugMessage: googleCancelled)));
      final SignUpCubit up = SignUpCubit(SignUpWithEmail(repo), SignInWithGoogle(repo));
      await up.submitWithGoogle();
      expect(up.state, isA<FormIdle>());
    });

    test('success → FormSuccess', () async {
      final c = _cubit(right(unit));
      await c.submitWithGoogle();
      expect(c.state, isA<FormSuccess>());
    });
  });

  group('SignInCubit.submitWithApple', () {
    test('cancellation (cancelled) → FormIdle', () async {
      final c = _cubit(
        left(const AuthFailure(debugMessage: 'unused')),
        appleResult: left(const AuthFailure(debugMessage: 'cancelled')),
      );
      await c.submitWithApple();
      expect(c.state, isA<FormIdle>());
    });

    test('cancellation (aborted) → FormIdle', () async {
      final c = _cubit(
        left(const AuthFailure(debugMessage: 'unused')),
        appleResult: left(const AuthFailure(debugMessage: 'aborted by user')),
      );
      await c.submitWithApple();
      expect(c.state, isA<FormIdle>());
    });

    test('technical failure → FormFailure with provider sentinel', () async {
      final c = _cubit(
        left(const AuthFailure(debugMessage: 'unused')),
        appleResult: left(const AuthFailure(debugMessage: 'credential error')),
      );
      await c.submitWithApple();
      final state = c.state;
      expect(state, isA<FormFailure>());
      expect((state as FormFailure).message, '_provider:apple_unavailable');
    });
  });
}
