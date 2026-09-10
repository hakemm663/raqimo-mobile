import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class SignOut implements UseCase<Unit, NoParams> {
  final AuthRepository _repository;
  const SignOut(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repository.signOut();
}
