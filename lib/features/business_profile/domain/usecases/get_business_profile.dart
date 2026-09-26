import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/business_profile.dart';
import '../repositories/business_profile_repository.dart';

class GetBusinessProfile implements UseCase<BusinessProfile, String> {
  const GetBusinessProfile(this._repository);
  final BusinessProfileRepository _repository;

  @override
  Future<Either<Failure, BusinessProfile>> call(String businessId) =>
      _repository.getProfile(businessId);
}
