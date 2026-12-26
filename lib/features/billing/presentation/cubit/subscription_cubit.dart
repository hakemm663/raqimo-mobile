import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../billing_flags.dart';
import '../../domain/entities/plan.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/usecases/billing_usecases.dart';
import 'subscription_state.dart';

class SubscriptionCubit extends Cubit<SubscriptionState> {
  SubscriptionCubit(this._plans, this._subscription, this._usage, this._checkout, this._status, this._cancel,
      {this.canBuy = kPlanPurchaseEnabled})
      : super(const SubscriptionLoading());

  final GetPlans _plans;
  final GetSubscription _subscription;
  final GetPlanUsage _usage;
  final StartCheckout _checkout;
  final GetCheckoutStatus _status;
  final CancelSubscription _cancel;
  final bool canBuy;

  /// A quiet reload that fails keeps what is on the screen.
  Future<void> load({bool quiet = false}) async {
    final SubscriptionState before = state;
    final bool keep = quiet && before is SubscriptionLoaded;
    if (!keep) emit(const SubscriptionLoading());
    final (Either<Failure, Subscription> sub, Either<Failure, List<Plan>> plans) =
        await (_subscription(), _plans()).wait;
    if (isClosed) return;
    final Failure? failure = sub.getLeft().toNullable() ?? plans.getLeft().toNullable();
    if (failure != null) {
      if (!keep) emit(SubscriptionError(failure));
      return;
    }
    final Subscription current = sub.toNullable()!;
    // An ended plan has nothing to count; the page offers the plans instead.
    final PlanUsage? usage = current.isActive ? await _usage(current) : null;
    if (isClosed) return;
    emit(SubscriptionLoaded(
      current: current,
      plans: plans.toNullable()!,
      canBuy: canBuy,
      usage: usage,
      waitingFor: keep ? before.waitingFor : null,
    ));
  }

  /// The payment page to open, or why there is none.
  Future<Either<Failure, String>> checkout(String planId) async {
    final SubscriptionState s = state;
    // Never start a purchase in a build that may not sell, whatever the page shows.
    if (s is! SubscriptionLoaded || !canBuy) return left(const UnknownFailure());
    final Either<Failure, Checkout> r = await _checkout(planId);
    if (!isClosed) r.fold((_) {}, (Checkout c) => emit(s.waiting(c.orderId)));
    return r.map((Checkout c) => c.url);
  }

  /// Asks the server whether Paymob confirmed the payment. Coming back from
  /// the browser proves nothing by itself.
  Future<CheckoutStatus?> checkPayment() async {
    final SubscriptionState s = state;
    if (s is! SubscriptionLoaded || s.waitingFor == null) return null;
    final CheckoutStatus? status = (await _status(s.waitingFor!)).toNullable();
    if (isClosed || status == null || status == CheckoutStatus.pending) return status;
    // Another check may have finished first.
    if (state case SubscriptionLoaded(:final String waitingFor) when waitingFor == s.waitingFor) {
      emit(s.waiting(null));
      if (status == CheckoutStatus.paid) await load(quiet: true);
      return status;
    }
    return null;
  }

  Future<Failure?> cancel() async {
    final Either<Failure, Unit> r = await _cancel();
    if (r.isRight() && !isClosed) await load(quiet: true);
    return r.getLeft().toNullable();
  }
}
