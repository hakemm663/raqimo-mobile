import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/plan.dart';
import '../entities/subscription.dart';

abstract interface class BillingRepository {
  Future<Either<Failure, List<Plan>>> getPlans();
  Future<Either<Failure, Subscription>> getSubscription();

  /// Starts a Paymob checkout for [planId]; returns the hosted checkout URL.
  Future<Either<Failure, String>> checkout(String planId);

  Future<Either<Failure, Unit>> cancel();
}
