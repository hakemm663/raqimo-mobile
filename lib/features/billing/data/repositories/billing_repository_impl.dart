import 'package:fpdart/fpdart.dart';

import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/plan.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/repositories/billing_repository.dart';
import '../datasources/billing_remote_data_source.dart';

class BillingRepositoryImpl implements BillingRepository {
  const BillingRepositoryImpl(this._remote);
  final BillingRemoteDataSource _remote;

  Future<Either<Failure, T>> _try<T>(Future<T> Function() call) async {
    try {
      return right(await call());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Plan>>> getPlans() => _try(_remote.getPlans);
  @override
  Future<Either<Failure, Subscription>> getSubscription() => _try(_remote.getSubscription);
  @override
  Future<Either<Failure, PlanUse>> getAiUse() => _try(_remote.getAiUse);
  @override
  Future<Either<Failure, int>> getWhatsAppMessages() => _try(_remote.getWhatsAppMessages);
  @override
  Future<Either<Failure, Checkout>> checkout(String planId) => _try(() => _remote.checkout(planId));
  @override
  Future<Either<Failure, CheckoutStatus>> checkoutStatus(String orderId) => _try(() => _remote.checkoutStatus(orderId));
  @override
  Future<Either<Failure, Unit>> cancel() => _try(() async {
        await _remote.cancel();
        return unit;
      });
}
