import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/presentation/form_submission_state.dart';
import 'package:raqimo/features/auth/domain/repositories/auth_repository.dart';
import 'package:raqimo/features/auth/domain/usecases/update_password.dart';
import 'package:raqimo/features/auth/domain/usecases/verify_password_reset_otp.dart';
import 'package:raqimo/features/auth/presentation/cubit/otp_verification_cubit.dart';
import 'package:raqimo/features/auth/presentation/cubit/reset_password_cubit.dart';

/// Minimal fake — only the reset-related members are exercised; everything
/// else throws so an accidental call fails loudly.
class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.verifyResult, this.updateResult});
  final Either<Failure, Unit>? verifyResult;
  final Either<Failure, Unit>? updateResult;

  String? verifiedEmail;
  String? verifiedToken;
  String? updatedPassword;

  @override
  Future<Either<Failure, Unit>> verifyPasswordResetOtp({
    required String email,
    required String token,
  }) async {
    verifiedEmail = email;
    verifiedToken = token;
    return verifyResult!;
  }

  @override
  Future<Either<Failure, Unit>> updatePassword(String newPassword) async {
    updatedPassword = newPassword;
    return updateResult!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  group('OtpVerificationCubit', () {
    test('emits [Submitting, Success] and forwards email + token on a valid code', () async {
      final repo = _FakeAuthRepository(verifyResult: right(unit));
      final cubit = OtpVerificationCubit(VerifyPasswordResetOtp(repo));

      final Future<void> expectation = expectLater(
        cubit.stream,
        emitsInOrder(<Matcher>[isA<FormSubmitting>(), isA<FormSuccess>()]),
      );

      await cubit.verify(email: 'a@b.com', token: '12345678');
      await expectation;

      expect(repo.verifiedEmail, 'a@b.com');
      expect(repo.verifiedToken, '12345678');
      await cubit.close();
    });

    test('emits [Submitting, Failure] on a wrong/expired code', () async {
      final repo = _FakeAuthRepository(verifyResult: left(const AuthFailure()));
      final cubit = OtpVerificationCubit(VerifyPasswordResetOtp(repo));

      final Future<void> expectation = expectLater(
        cubit.stream,
        emitsInOrder(<Matcher>[isA<FormSubmitting>(), isA<FormFailure>()]),
      );

      await cubit.verify(email: 'a@b.com', token: '00000000');
      await expectation;
      await cubit.close();
    });
  });

  group('ResetPasswordCubit', () {
    test('emits [Submitting, Success] and forwards the new password', () async {
      final repo = _FakeAuthRepository(updateResult: right(unit));
      final cubit = ResetPasswordCubit(UpdatePassword(repo));

      final Future<void> expectation = expectLater(
        cubit.stream,
        emitsInOrder(<Matcher>[isA<FormSubmitting>(), isA<FormSuccess>()]),
      );

      await cubit.submit('Aa1!aaaa');
      await expectation;

      expect(repo.updatedPassword, 'Aa1!aaaa');
      await cubit.close();
    });

    test('emits [Submitting, Failure] when the update fails', () async {
      final repo = _FakeAuthRepository(updateResult: left(const ServerFailure()));
      final cubit = ResetPasswordCubit(UpdatePassword(repo));

      final Future<void> expectation = expectLater(
        cubit.stream,
        emitsInOrder(<Matcher>[isA<FormSubmitting>(), isA<FormFailure>()]),
      );

      await cubit.submit('Aa1!aaaa');
      await expectation;
      await cubit.close();
    });
  });
}
