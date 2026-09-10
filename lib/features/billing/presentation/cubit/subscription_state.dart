import '../../domain/entities/plan.dart';
import '../../domain/entities/subscription.dart';

sealed class SubscriptionState {
  const SubscriptionState();
}

class SubscriptionLoading extends SubscriptionState {
  const SubscriptionLoading();
}

class SubscriptionLoaded extends SubscriptionState {
  const SubscriptionLoaded({
    required this.plans,
    required this.current,
    this.checkoutInProgressPlanId,
  });

  final List<Plan> plans;
  final Subscription current;

  /// Non-null while a checkout is being started for that plan.
  final String? checkoutInProgressPlanId;

  SubscriptionLoaded copyWith({String? checkoutInProgressPlanId, bool clearBusy = false}) =>
      SubscriptionLoaded(
        plans: plans,
        current: current,
        checkoutInProgressPlanId:
            clearBusy ? null : (checkoutInProgressPlanId ?? this.checkoutInProgressPlanId),
      );
}

class SubscriptionError extends SubscriptionState {
  const SubscriptionError(this.message);
  final String message;
}
