import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../notifications/domain/entities/app_notification.dart';
import '../../../notifications/domain/usecases/notifications_usecases.dart';
import '../../domain/entities/cashier_review.dart';
import '../../domain/usecases/pos_usecases.dart';

enum ReviewPeriod {
  today(0),
  week(6),
  month(29);

  const ReviewPeriod(this.daysBack);
  final int daysBack;

  DateTime from(DateTime now) => DateTime(now.year, now.month, now.day - daysBack);
}

sealed class CashierReviewState {
  const CashierReviewState();
}

class CashierReviewLoading extends CashierReviewState {
  const CashierReviewLoading();
}

class CashierReviewFailed extends CashierReviewState {
  const CashierReviewFailed(this.failure);
  final Failure failure;
}

class CashierReviewLoaded extends CashierReviewState {
  const CashierReviewLoaded(this.review, this.alerts);
  final CashierReview review;

  /// Drawer differences, refunds and large discounts the server reported.
  final List<AppNotification> alerts;
}

class CashierReviewCubit extends Cubit<CashierReviewState> {
  CashierReviewCubit(this._review, this._notifications) : super(const CashierReviewLoading());
  final GetCashierReview _review;
  final GetNotifications _notifications;

  static const Set<String> _alertTypes = <String>{'shift_difference', 'pos_return', 'till_discount'};

  ReviewPeriod period = ReviewPeriod.today;

  Future<void> show(ReviewPeriod p) {
    period = p;
    return load();
  }

  Future<void> load({bool quiet = false}) async {
    if (!quiet) emit(const CashierReviewLoading());
    final ReviewPeriod asked = period;
    final DateTime from = asked.from(DateTime.now());
    final Future<Either<Failure, List<AppNotification>>> news = _notifications(const NoParams());
    final Either<Failure, CashierReview> r = await _review(from);
    final List<AppNotification> all = (await news).toNullable() ?? const <AppNotification>[];
    if (isClosed || asked != period) return;
    r.fold(
      (Failure f) => quiet && state is CashierReviewLoaded ? null : emit(CashierReviewFailed(f)),
      (CashierReview v) => emit(CashierReviewLoaded(v, <AppNotification>[
        for (final AppNotification n in all)
          if (_alertTypes.contains(n.type) && !n.createdAt.isBefore(from)) n,
      ])),
    );
  }
}
