import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class SignInWithEmailParams {
  final String email;
  final String password;
  const SignInWithEmailParams({required this.email, required this.password});
}

class SignInWithEmail implements UseCase<AppUser, SignInWithEmailParams> {
  final AuthRepository _repository;
  const SignInWithEmail(this._repository);

  @override
  Future<Either<Failure, AppUser>> call(SignInWithEmailParams params) {
    return _repository.signInWithEmail(email: params.email, password: params.password);
  }
}
