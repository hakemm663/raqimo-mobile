import 'package:fpdart/fpdart.dart';

import '../../../error/failures.dart';
import '../../../usecases/usecase.dart';
import '../entities/business.dart';
import '../repositories/business_repository.dart';

class CreateBusiness implements UseCase<BusinessSummary, CreateBusinessParams> {
  const CreateBusiness(this._repository);
  final BusinessRepository _repository;

  @override
  Future<Either<Failure, BusinessSummary>> call(CreateBusinessParams params) =>
      _repository.createBusiness(name: params.name);
}

class CreateBusinessParams {
  const CreateBusinessParams({required this.name});
  final String name;
}
