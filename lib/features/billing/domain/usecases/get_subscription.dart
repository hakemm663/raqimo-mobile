import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/subscription.dart';
import '../repositories/billing_repository.dart';

class GetSubscription {
  const GetSubscription(this._repository);
  final BillingRepository _repository;

  Future<Either<Failure, Subscription>> call() =>
      _repository.getSubscription();
}
