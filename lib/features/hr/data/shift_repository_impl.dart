import 'package:fpdart/fpdart.dart';
import '../../../core/api/guard_api.dart';
import '../../../core/error/failures.dart';
import '../domain/entities/shift.dart';
import '../domain/repositories/shift_repository.dart';
import 'shift_remote_data_source.dart';

class ShiftRepositoryImpl implements ShiftRepository {
  const ShiftRepositoryImpl(this._remote);
  final ShiftRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Shift>>> shifts() => guardApi(_remote.shifts);
  @override
  Future<Either<Failure, Unit>> save(Shift shift) => guardApiUnit(() => _remote.save(shift));
  @override
  Future<Either<Failure, Unit>> remove(String id) => guardApiUnit(() => _remote.remove(id));
}
