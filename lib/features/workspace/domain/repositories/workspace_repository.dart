import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/workspace_entities.dart';

abstract interface class WorkspaceRepository {
  Future<Either<Failure, WorkspaceAccess>> access();
  Future<Either<Failure, TodayCounters>> today();

  Future<Either<Failure, List<WorkTask>>> tasks({required bool mine, String due});
  Future<Either<Failure, WorkTask>> createTask({required String title, DateTime? dueDate, String? assigneeId});
  Future<Either<Failure, WorkTask>> setTaskStatus(String id, String status);

  Future<Either<Failure, List<Delivery>>> deliveries({required bool mine, required bool active});
  Future<Either<Failure, Delivery>> deliveryProgress(String id, String status,
      {String? note, GeoPoint? at, double? cash});
  Future<Either<Failure, Unit>> pingLocation(String id, GeoPoint at);

  /// Assign or unassign ([courierUserId] null) a courier to a delivery.
  Future<Either<Failure, Delivery>> assignCourier(String id, String? courierUserId);

  Future<Either<Failure, AttendanceToday>> attendanceToday();
  Future<Either<Failure, List<AttendanceDay>>> myAttendance(DateTime from, DateTime to);
  Future<Either<Failure, Unit>> clockIn(GeoPoint? at, {bool? remote});
  Future<Either<Failure, Unit>> clockOut();
  Future<Either<Failure, List<LeaveRequest>>> leave();
  Future<Either<Failure, List<LeaveRequest>>> pendingLeave();
  Future<Either<Failure, Unit>> requestLeave(
      {required String kind, required DateTime start, required DateTime end, String? reason});
  Future<Either<Failure, Unit>> decideLeave(String id, bool approve);

  Future<Either<Failure, List<TeamMember>>> team();
  Future<Either<Failure, String>> createEmployee(
      {required String name, required String email, required WorkRole role, String? jobTitle});
  Future<Either<Failure, Unit>> cancelLeave(String id);
  Future<Either<Failure, MyHr>> myHr();
  Future<Either<Failure, String>> documentUrl(String id);
  Future<Either<Failure, HrGoal>> goalProgress(String id, int progress);
}

/// Device position (one shot). Null when permission is denied or GPS is off.
abstract interface class LocationRepository {
  Future<GeoPoint?> current();
}
