import 'package:fpdart/fpdart.dart';
import 'package:postgrest/postgrest.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_data_source.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource _remote;
  const DashboardRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, DashboardSummary>> getSummary({
    required DateTime periodStart,
    required DateTime periodEnd,
  }) async {
    try {
      final DashboardSummary summary = await _remote.getSummary(
        periodStart: periodStart,
        periodEnd: periodEnd,
      );
      return right(summary);
    } on PostgrestException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
