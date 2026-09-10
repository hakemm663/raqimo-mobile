import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class SendPasswordResetEmail implements UseCase<Unit, String> {
  final AuthRepository _repository;
  const SendPasswordResetEmail(this._repository);

  @override
  Future<Either<Failure, Unit>> call(String email) => _repository.sendPasswordResetEmail(email);
}
