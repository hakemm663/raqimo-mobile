import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/presentation/form_submission_state.dart';
import 'package:raqimo/features/auth/domain/repositories/auth_repository.dart';
import 'package:raqimo/features/auth/domain/usecases/confirm_password_reset.dart';
import 'package:raqimo/features/auth/presentation/cubit/reset_password_cubit.dart';

/// Minimal fake — only [confirmPasswordReset] is exercised; every other
/// member throws so an accidental call fails loudly.
class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this._result);
  final Either<Failure, Unit> _result;

  ConfirmPasswordResetArgsSeen? seen;

  @override
  Future<Either<Failure, Unit>> confirmPasswordReset({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    seen = ConfirmPasswordResetArgsSeen(email, token, newPassword);
    return _result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

class ConfirmPasswordResetArgsSeen {
  const ConfirmPasswordResetArgsSeen(this.email, this.token, this.newPassword);
  final String email;
  final String token;
  final String newPassword;
}

void main() {
  group('ResetPasswordCubit', () {
    test('emits [Submitting, Success] and forwards args on success', () async {
      final repo = _FakeAuthRepository(right(unit));
      final cubit = ResetPasswordCubit(ConfirmPasswordReset(repo));

      final Future<void> expectation = expectLater(
        cubit.stream,
        emitsInOrder(<Matcher>[isA<FormSubmitting>(), isA<FormSuccess>()]),
      );

      await cubit.submit(email: 'a@b.com', token: '12345678', newPassword: 'Aa1!aaaa');
      await expectation;

      expect(repo.seen?.email, 'a@b.com');
      expect(repo.seen?.token, '12345678');
      expect(repo.seen?.newPassword, 'Aa1!aaaa');

      await cubit.close();
    });

    test('emits [Submitting, Failure] on an invalid/expired code', () async {
      final repo = _FakeAuthRepository(left(const AuthFailure()));
      final cubit = ResetPasswordCubit(ConfirmPasswordReset(repo));

      final Future<void> expectation = expectLater(
        cubit.stream,
        emitsInOrder(<Matcher>[isA<FormSubmitting>(), isA<FormFailure>()]),
      );

      await cubit.submit(email: 'a@b.com', token: '00000000', newPassword: 'Aa1!aaaa');
      await expectation;

      await cubit.close();
    });
  });
}
