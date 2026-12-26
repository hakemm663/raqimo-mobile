import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/plan.dart';
import '../entities/subscription.dart';

abstract interface class BillingRepository {
  Future<Either<Failure, List<Plan>>> getPlans();
  Future<Either<Failure, Subscription>> getSubscription();

  /// AI questions today, as used and allowed.
  Future<Either<Failure, PlanUse>> getAiUse();
  Future<Either<Failure, int>> getWhatsAppMessages();

  /// Starts a Paymob payment for [planId]. Only Paymob's confirmation to the
  /// server changes the plan.
  Future<Either<Failure, Checkout>> checkout(String planId);
  Future<Either<Failure, CheckoutStatus>> checkoutStatus(String orderId);

  /// Stops the renewal; the plan runs until the paid period ends.
  Future<Either<Failure, Unit>> cancel();
}
