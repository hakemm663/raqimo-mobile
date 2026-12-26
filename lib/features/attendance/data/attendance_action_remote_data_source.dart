import '../../../core/api/backend_api_client.dart';
import '../domain/entities/attendance_entities.dart';

/// Fine-grained attendance actions.
/// Paths verified against openapi.json:
///   POST /hr/attendance/break       (StartBreakDto: { kind })
///   POST /hr/attendance/break/end   (no body)
///   POST /hr/attendance/ping        (NO body — heartbeat only; LocationPingDto is for deliveries)
///   POST /hr/attendance/away        (AwayDto: { kind })
class AttendanceActionRemoteDataSource {
  const AttendanceActionRemoteDataSource(this._c);
  final BackendApiClient _c;

  Future<void> startBreak(BreakKind kind) =>
      _c.post('/hr/attendance/break', body: <String, dynamic>{'kind': kind.name});

  Future<void> endBreak() =>
      _c.post('/hr/attendance/break/end', body: const <String, dynamic>{});

  /// POST /hr/attendance/ping — no body.
  Future<void> ping() =>
      _c.post('/hr/attendance/ping', body: const <String, dynamic>{});

  Future<void> logAway(BreakKind kind) =>
      _c.post('/hr/attendance/away', body: <String, dynamic>{'kind': kind.name});
}
