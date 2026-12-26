import 'package:fpdart/fpdart.dart';
import '../../../core/api/backend_api_client.dart';
import '../../../core/error/api_failure.dart';
import '../../../core/error/failures.dart';
import '../domain/entities/attendance_entities.dart';
import '../domain/repositories/attendance_action_repository.dart';
import 'attendance_action_remote_data_source.dart';

class AttendanceActionRepositoryImpl implements AttendanceActionRepository {
  const AttendanceActionRepositoryImpl(this._remote);
  final AttendanceActionRemoteDataSource _remote;

  Future<Either<Failure, Unit>> _unit(Future<void> Function() run) async {
    try {
      await run();
      return right(unit);
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> startBreak(BreakKind kind) =>
      _unit(() => _remote.startBreak(kind));

  @override
  Future<Either<Failure, Unit>> endBreak() => _unit(_remote.endBreak);

  @override
  Future<Either<Failure, Unit>> ping() => _unit(_remote.ping);

  @override
  Future<Either<Failure, Unit>> logAway(BreakKind kind) =>
      _unit(() => _remote.logAway(kind));
}
