import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/home_summary.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_remote_data_source.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource _remote;
  const HomeRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, HomeSummary>> getSummary() async {
    try {
      return right(await _remote.getSummary());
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
