import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../repositories/billing_repository.dart';

class StartCheckout {
  const StartCheckout(this._repository);
  final BillingRepository _repository;

  Future<Either<Failure, String>> call(String planId) =>
      _repository.checkout(planId);
}
