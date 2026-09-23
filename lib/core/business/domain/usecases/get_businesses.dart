import 'package:fpdart/fpdart.dart';

import '../../../error/failures.dart';
import '../../../usecases/usecase.dart';
import '../entities/business.dart';
import '../repositories/business_repository.dart';

class GetBusinesses implements UseCase<List<BusinessSummary>, NoParams> {
  const GetBusinesses(this._repository);
  final BusinessRepository _repository;

  @override
  Future<Either<Failure, List<BusinessSummary>>> call(NoParams params) =>
      _repository.getBusinesses();
}
