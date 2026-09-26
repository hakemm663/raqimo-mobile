import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/business_profile_repository.dart';

class DeleteBusinessLogo implements UseCase<Unit, String> {
  const DeleteBusinessLogo(this._repository);
  final BusinessProfileRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String businessId) =>
      _repository.deleteLogo(businessId);
}
