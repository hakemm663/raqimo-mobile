import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class VerifyPasswordResetOtp implements UseCase<Unit, VerifyPasswordResetOtpParams> {
  final AuthRepository _repository;
  const VerifyPasswordResetOtp(this._repository);

  @override
  Future<Either<Failure, Unit>> call(VerifyPasswordResetOtpParams params) =>
      _repository.verifyPasswordResetOtp(email: params.email, token: params.token);
}

class VerifyPasswordResetOtpParams {
  final String email;
  final String token;
  const VerifyPasswordResetOtpParams({required this.email, required this.token});
}
