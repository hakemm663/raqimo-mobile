import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class ConfirmPasswordReset implements UseCase<Unit, ConfirmPasswordResetParams> {
  final AuthRepository _repository;
  const ConfirmPasswordReset(this._repository);

  @override
  Future<Either<Failure, Unit>> call(ConfirmPasswordResetParams params) =>
      _repository.confirmPasswordReset(
        email: params.email,
        token: params.token,
        newPassword: params.newPassword,
      );
}

class ConfirmPasswordResetParams {
  final String email;
  final String token;
  final String newPassword;

  const ConfirmPasswordResetParams({
    required this.email,
    required this.token,
    required this.newPassword,
  });
}
