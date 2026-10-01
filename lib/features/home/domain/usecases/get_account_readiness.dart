import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/account_readiness.dart';
import '../repositories/account_health_repository.dart';

/// Returns the account-readiness ring straight from the backend
/// `account-health` endpoint (same source as the website). No client-side
/// computation — the % and checklist are the backend's.
class GetAccountReadiness implements UseCase<AccountReadiness, NoParams> {
  const GetAccountReadiness(this._repository);
  final AccountHealthRepository _repository;

  @override
  Future<Either<Failure, AccountReadiness>> call(NoParams params) =>
      _repository.getAccountHealth();
}
