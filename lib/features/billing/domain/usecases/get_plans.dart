import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/plan.dart';
import '../repositories/billing_repository.dart';

class GetPlans {
  const GetPlans(this._repository);
  final BillingRepository _repository;

  Future<Either<Failure, List<Plan>>> call() => _repository.getPlans();
}
