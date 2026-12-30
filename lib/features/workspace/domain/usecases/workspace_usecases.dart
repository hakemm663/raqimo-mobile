import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/workspace_entities.dart';
import '../repositories/workspace_repository.dart';

/// Thin use cases over [WorkspaceRepository]; cubits depend only on these.

class GetWorkspaceAccess implements UseCase<WorkspaceAccess, NoParams> {
  const GetWorkspaceAccess(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, WorkspaceAccess>> call(NoParams _) => _r.access();
}

class GetTodayCounters implements UseCase<TodayCounters, NoParams> {
  const GetTodayCounters(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, TodayCounters>> call(NoParams _) => _r.today();
}

class GetTasks implements UseCase<List<WorkTask>, ({bool mine, String due})> {
  const GetTasks(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, List<WorkTask>>> call(({bool mine, String due}) p) => _r.tasks(mine: p.mine, due: p.due);
}

class CreateTask implements UseCase<WorkTask, ({String title, DateTime? dueDate, String? assigneeId})> {
  const CreateTask(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, WorkTask>> call(({String title, DateTime? dueDate, String? assigneeId}) p) {
    final String title = p.title.trim();
    if (title.isEmpty) return Future.value(left(const ValidationFailure('title')));
    return _r.createTask(title: title, dueDate: p.dueDate, assigneeId: p.assigneeId);
  }
}

class SetTaskStatus implements UseCase<WorkTask, ({String id, String status})> {
  const SetTaskStatus(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, WorkTask>> call(({String id, String status}) p) => _r.setTaskStatus(p.id, p.status);
}

class GetDeliveries implements UseCase<List<Delivery>, ({bool mine, bool active})> {
  const GetDeliveries(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, List<Delivery>>> call(({bool mine, bool active}) p) =>
      _r.deliveries(mine: p.mine, active: p.active);
}

class UpdateDeliveryProgress
    implements UseCase<Delivery, ({String id, String status, String? note, GeoPoint? at, double? cash})> {
  const UpdateDeliveryProgress(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, Delivery>> call(({String id, String status, String? note, GeoPoint? at, double? cash}) p) {
    if (p.status == 'failed' && (p.note?.trim().isEmpty ?? true)) {
      return Future.value(left(const ValidationFailure('reason')));
    }
    return _r.deliveryProgress(p.id, p.status, note: p.note?.trim(), at: p.at, cash: p.cash);
  }
}

class AssignCourier implements UseCase<Delivery, ({String id, String? courierUserId})> {
  const AssignCourier(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, Delivery>> call(({String id, String? courierUserId}) p) =>
      _r.assignCourier(p.id, p.courierUserId);
}

class PingDeliveryLocation implements UseCase<Unit, ({String id, GeoPoint at})> {
  const PingDeliveryLocation(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, Unit>> call(({String id, GeoPoint at}) p) => _r.pingLocation(p.id, p.at);
}

class GetCurrentPosition {
  const GetCurrentPosition(this._loc);
  final LocationRepository _loc;
  Future<GeoPoint?> call() => _loc.current();
}

/// My last seven days, oldest first, today included.
class GetMyWeek implements UseCase<List<AttendanceDay>, DateTime> {
  const GetMyWeek(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, List<AttendanceDay>>> call(DateTime today) async =>
      (await _r.myAttendance(DateTime(today.year, today.month, today.day - 6), today))
          .map((List<AttendanceDay> rows) => lastSevenDays(rows, today));
}

class GetAttendanceToday implements UseCase<AttendanceToday, NoParams> {
  const GetAttendanceToday(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, AttendanceToday>> call(NoParams _) => _r.attendanceToday();
}

/// `remote` null lets the server decide from the person's work settings.
class ClockIn implements UseCase<Unit, ({GeoPoint? at, bool? remote})> {
  const ClockIn(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, Unit>> call(({GeoPoint? at, bool? remote}) p) => _r.clockIn(p.at, remote: p.remote);
}

class ClockOut implements UseCase<Unit, NoParams> {
  const ClockOut(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, Unit>> call(NoParams _) => _r.clockOut();
}

class GetLeave implements UseCase<List<LeaveRequest>, NoParams> {
  const GetLeave(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, List<LeaveRequest>>> call(NoParams _) => _r.leave();
}

/// Requests that nobody has decided yet.
class GetPendingLeave implements UseCase<List<LeaveRequest>, NoParams> {
  const GetPendingLeave(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, List<LeaveRequest>>> call(NoParams _) => _r.pendingLeave();
}

class RequestLeave implements UseCase<Unit, ({String kind, DateTime start, DateTime end, String? reason})> {
  const RequestLeave(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, Unit>> call(({String kind, DateTime start, DateTime end, String? reason}) p) {
    if (p.end.isBefore(p.start)) return Future.value(left(const ValidationFailure('end')));
    return _r.requestLeave(kind: p.kind, start: p.start, end: p.end, reason: p.reason);
  }
}

class DecideLeave implements UseCase<Unit, ({String id, bool approve})> {
  const DecideLeave(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, Unit>> call(({String id, bool approve}) p) => _r.decideLeave(p.id, p.approve);
}

class GetTeam implements UseCase<List<TeamMember>, NoParams> {
  const GetTeam(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, List<TeamMember>>> call(NoParams _) => _r.team();
}

class CreateEmployee implements UseCase<String, ({String name, String email, WorkRole role, String? jobTitle})> {
  const CreateEmployee(this._r);
  final WorkspaceRepository _r;
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  @override
  Future<Either<Failure, String>> call(({String name, String email, WorkRole role, String? jobTitle}) p) {
    if (p.name.trim().isEmpty) return Future.value(left(const ValidationFailure('name')));
    if (!_email.hasMatch(p.email.trim())) return Future.value(left(const ValidationFailure('email')));
    if (p.role == WorkRole.owner) return Future.value(left(const ValidationFailure('role')));
    return _r.createEmployee(name: p.name.trim(), email: p.email.trim(), role: p.role, jobTitle: p.jobTitle);
  }
}

class CancelLeave implements UseCase<Unit, String> {
  const CancelLeave(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, Unit>> call(String id) => _r.cancelLeave(id);
}

class GetMyHr implements UseCase<MyHr, NoParams> {
  const GetMyHr(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, MyHr>> call(NoParams _) => _r.myHr();
}

/// A short-lived link to open one of the caller's HR documents.
class GetHrDocumentUrl implements UseCase<String, String> {
  const GetHrDocumentUrl(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, String>> call(String id) => _r.documentUrl(id);
}

class UpdateGoalProgress implements UseCase<HrGoal, ({String id, int progress})> {
  const UpdateGoalProgress(this._r);
  final WorkspaceRepository _r;
  @override
  Future<Either<Failure, HrGoal>> call(({String id, int progress}) p) {
    if (p.progress < 0 || p.progress > 100) return Future.value(left(const ValidationFailure('progress')));
    return _r.goalProgress(p.id, p.progress);
  }
}
