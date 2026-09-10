import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../repositories/billing_repository.dart';

class CancelSubscription {
  const CancelSubscription(this._repository);
  final BillingRepository _repository;

  Future<Either<Failure, Unit>> call() => _repository.cancel();
}
