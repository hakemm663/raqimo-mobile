import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class SignInWithGoogle implements UseCase<Unit, NoParams> {
  final AuthRepository _repository;
  const SignInWithGoogle(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repository.signInWithGoogle();
}
