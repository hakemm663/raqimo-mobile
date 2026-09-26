import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/account_readiness.dart';
import '../../domain/repositories/account_health_repository.dart';
import '../datasources/account_health_remote_data_source.dart';

class AccountHealthRepositoryImpl implements AccountHealthRepository {
  const AccountHealthRepositoryImpl(this._remote);
  final AccountHealthRemoteDataSource _remote;

  @override
  Future<Either<Failure, AccountReadiness>> getAccountHealth() async {
    try {
      return right(await _remote.getAccountHealth());
    } on BackendApiException catch (e) {
      return left(
        e.isNetwork
            ? NetworkFailure(debugMessage: e.message)
            : ServerFailure(debugMessage: e.message),
      );
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
