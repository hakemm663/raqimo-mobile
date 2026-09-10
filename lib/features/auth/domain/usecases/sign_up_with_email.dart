import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class SignUpWithEmailParams {
  final String email;
  final String password;
  final String displayName;
  final String businessName;
  const SignUpWithEmailParams({
    required this.email,
    required this.password,
    required this.displayName,
    required this.businessName,
  });
}

class SignUpWithEmail implements UseCase<AppUser, SignUpWithEmailParams> {
  final AuthRepository _repository;
  const SignUpWithEmail(this._repository);

  @override
  Future<Either<Failure, AppUser>> call(SignUpWithEmailParams params) {
    return _repository.signUpWithEmail(
      email: params.email,
      password: params.password,
      displayName: params.displayName,
      businessName: params.businessName,
    );
  }
}
