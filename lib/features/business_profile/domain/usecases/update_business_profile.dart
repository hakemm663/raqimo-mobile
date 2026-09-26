import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/business_profile.dart';
import '../repositories/business_profile_repository.dart';

class UpdateBusinessProfile
    implements UseCase<BusinessProfile, UpdateBusinessProfileParams> {
  const UpdateBusinessProfile(this._repository);
  final BusinessProfileRepository _repository;

  @override
  Future<Either<Failure, BusinessProfile>> call(
    UpdateBusinessProfileParams params,
  ) =>
      _repository.updateProfile(params.businessId, params.payload);
}

class UpdateBusinessProfileParams {
  const UpdateBusinessProfileParams({
    required this.businessId,
    required this.payload,
  });

  final String businessId;

  /// camelCase UpdateBusinessDto fields — see [BusinessProfile.toUpdatePayload].
  final Map<String, dynamic> payload;
}
