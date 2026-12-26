import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class ChangePassword implements UseCase<PasswordChange, ({String? current, String next})> {
  const ChangePassword(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, PasswordChange>> call(({String? current, String next}) p) async => p.current == p.next
      ? right(PasswordChange.sameAsOld)
      : _repository.changePassword(current: p.current, next: p.next);
}

class SignOutOthers implements UseCase<Unit, NoParams> {
  const SignOutOthers(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repository.signOutOthers();
}

/// False: the person closed the Google window, nothing to report.
class LinkGoogle implements UseCase<bool, NoParams> {
  const LinkGoogle(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, bool>> call(NoParams params) => _repository.linkGoogle();
}

class UnlinkGoogle implements UseCase<Unit, NoParams> {
  const UnlinkGoogle(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repository.unlinkGoogle();
}
