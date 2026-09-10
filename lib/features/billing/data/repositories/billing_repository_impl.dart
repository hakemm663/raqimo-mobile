import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/plan.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/repositories/billing_repository.dart';
import '../datasources/billing_remote_data_source.dart';

class BillingRepositoryImpl implements BillingRepository {
  const BillingRepositoryImpl(this._remote);
  final BillingRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Plan>>> getPlans() async {
    try {
      return right(await _remote.getPlans());
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Subscription>> getSubscription() async {
    try {
      return right(await _remote.getSubscription());
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> checkout(String planId) async {
    try {
      return right(await _remote.checkout(planId));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> cancel() async {
    try {
      await _remote.cancel();
      return right(unit);
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
