import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/attendance_entities.dart';
import '../repositories/attendance_action_repository.dart';

class StartBreak implements UseCase<Unit, BreakKind> {
  const StartBreak(this._r);
  final AttendanceActionRepository _r;
  @override
  Future<Either<Failure, Unit>> call(BreakKind kind) => _r.startBreak(kind);
}

class EndBreak implements UseCase<Unit, NoParams> {
  const EndBreak(this._r);
  final AttendanceActionRepository _r;
  @override
  Future<Either<Failure, Unit>> call(NoParams _) => _r.endBreak();
}

/// Heartbeat — POST /hr/attendance/ping sends NO body.
class PingAttendance implements UseCase<Unit, NoParams> {
  const PingAttendance(this._r);
  final AttendanceActionRepository _r;
  @override
  Future<Either<Failure, Unit>> call(NoParams _) => _r.ping();
}

class LogAway implements UseCase<Unit, BreakKind> {
  const LogAway(this._r);
  final AttendanceActionRepository _r;
  @override
  Future<Either<Failure, Unit>> call(BreakKind kind) => _r.logAway(kind);
}
