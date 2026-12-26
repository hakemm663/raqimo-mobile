import '../../../../core/error/failures.dart';
import '../../domain/entities/plan.dart';
import '../../domain/entities/subscription.dart';

sealed class SubscriptionState {
  const SubscriptionState();
}

class SubscriptionLoading extends SubscriptionState {
  const SubscriptionLoading();
}

class SubscriptionError extends SubscriptionState {
  const SubscriptionError(this.failure);
  final Failure failure;
}

class SubscriptionLoaded extends SubscriptionState {
  const SubscriptionLoaded(
      {required this.current, required this.plans, required this.canBuy, this.usage, this.waitingFor});
  final Subscription current;
  final List<Plan> plans;

  /// Off in store builds; the plan and its usage stay readable.
  final bool canBuy;

  /// Null once the plan has ended.
  final PlanUsage? usage;

  /// The payment that was opened in the browser and is not confirmed yet.
  final String? waitingFor;

  Plan? get plan => plans.where((Plan p) => p.id == current.plan).firstOrNull;

  SubscriptionLoaded waiting(String? orderId) =>
      SubscriptionLoaded(current: current, plans: plans, canBuy: canBuy, usage: usage, waitingFor: orderId);
}
