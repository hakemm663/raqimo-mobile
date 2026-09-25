import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class UpdatePassword implements UseCase<Unit, String> {
  final AuthRepository _repository;
  const UpdatePassword(this._repository);

  @override
  Future<Either<Failure, Unit>> call(String newPassword) =>
      _repository.updatePassword(newPassword);
}
