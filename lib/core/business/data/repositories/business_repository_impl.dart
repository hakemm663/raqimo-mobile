import 'package:fpdart/fpdart.dart';

import '../../../api/backend_api_client.dart';
import '../../../error/failures.dart';
import '../../domain/entities/business.dart';
import '../../domain/repositories/business_repository.dart';
import '../datasources/business_remote_data_source.dart';

class BusinessRepositoryImpl implements BusinessRepository {
  const BusinessRepositoryImpl(this._remote);
  final BusinessRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<BusinessSummary>>> getBusinesses() async {
    try {
      return right(await _remote.getBusinesses());
    } on BackendApiException catch (e) {
      return left(_map(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, BusinessSummary>> createBusiness({required String name}) async {
    try {
      return right(await _remote.createBusiness(name: name));
    } on BackendApiException catch (e) {
      return left(_map(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  Failure _map(BackendApiException e) => e.isNetwork
      ? NetworkFailure(debugMessage: e.message)
      : ServerFailure(debugMessage: e.message);
}
