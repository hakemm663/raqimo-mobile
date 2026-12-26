import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/attendance_entities.dart';

/// Fine-grained attendance actions not covered by the workspace AttendanceCubit.
/// Clock-in and clock-out stay in workspace; break, ping, away are here.
abstract interface class AttendanceActionRepository {
  /// POST /hr/attendance/break — start a break of [kind].
  Future<Either<Failure, Unit>> startBreak(BreakKind kind);

  /// POST /hr/attendance/break/end — end the current break.
  Future<Either<Failure, Unit>> endBreak();

  /// POST /hr/attendance/ping — heartbeat, NO body (confirmed in openapi.json).
  /// LocationPingDto belongs to /deliveries/{id}/location only.
  Future<Either<Failure, Unit>> ping();

  /// POST /hr/attendance/away — log an away period.
  Future<Either<Failure, Unit>> logAway(BreakKind kind);
}
