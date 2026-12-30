import 'package:fpdart/fpdart.dart';

import '../../../core/api/guard_api.dart';
import '../../../core/error/failures.dart';
import '../domain/entities/live_view.dart';
import '../domain/repositories/live_repository.dart';
import 'live_remote_data_source.dart';

class LiveRepositoryImpl implements LiveRepository {
  const LiveRepositoryImpl(this._remote);
  final LiveRemoteDataSource _remote;

  @override
  Future<Either<Failure, LiveView>> now() => guardApi(_remote.now);
}
