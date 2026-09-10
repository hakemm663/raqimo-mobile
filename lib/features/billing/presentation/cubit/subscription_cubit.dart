import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/plan.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/usecases/cancel_subscription.dart';
import '../../domain/usecases/get_plans.dart';
import '../../domain/usecases/get_subscription.dart';
import '../../domain/usecases/start_checkout.dart';
import 'subscription_state.dart';

class SubscriptionCubit extends Cubit<SubscriptionState> {
  SubscriptionCubit(
    this._getPlans,
    this._getSubscription,
    this._startCheckout,
    this._cancel,
  ) : super(const SubscriptionLoading());

  final GetPlans _getPlans;
  final GetSubscription _getSubscription;
  final StartCheckout _startCheckout;
  final CancelSubscription _cancel;

  Future<void> load() async {
    emit(const SubscriptionLoading());
    final results = await Future.wait<dynamic>(<Future<dynamic>>[
      _getPlans(),
      _getSubscription(),
    ]);
    final plansRes = results[0] as Either<Failure, List<Plan>>;
    final subRes = results[1] as Either<Failure, Subscription>;

    if (plansRes.isLeft() || subRes.isLeft()) {
      final Failure f = plansRes.getLeft().getOrElse(
          () => subRes.getLeft().getOrElse(() => const UnknownFailure()));
      emit(SubscriptionError(
          mapFailureToMessage(f, fallback: 'Could not load plans.')));
      return;
    }
    emit(SubscriptionLoaded(
      plans: plansRes.getOrElse((_) => <Plan>[]),
      current: subRes.getOrElse(
          (_) => const Subscription(plan: 'free', status: 'active')),
    ));
  }

  /// Starts a Paymob checkout; returns the checkout URL to open, or null on
  /// failure (with the error surfaced via [errorMessage]).
  String? _lastError;
  String? get errorMessage => _lastError;

  Future<String?> checkout(String planId) async {
    final current = state;
    if (current is! SubscriptionLoaded) return null;
    emit(current.copyWith(checkoutInProgressPlanId: planId));
    final result = await _startCheckout(planId);
    emit(current.copyWith(clearBusy: true));
    return result.fold(
      (f) {
        _lastError = mapFailureToMessage(f, fallback: 'Could not start checkout.');
        return null;
      },
      (url) {
        _lastError = null;
        return url;
      },
    );
  }

  Future<String?> cancel() async {
    final result = await _cancel();
    return result.fold(
      (f) => mapFailureToMessage(f, fallback: 'Could not cancel.'),
      (_) {
        load();
        return null;
      },
    );
  }
}
