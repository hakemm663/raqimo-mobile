import 'package:fpdart/fpdart.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/api/backend_api_client.dart';
import '../../../core/error/api_failure.dart';
import '../../../core/error/failures.dart';
import '../domain/entities/workspace_entities.dart';
import '../domain/repositories/workspace_repository.dart';
import 'workspace_remote_data_source.dart';

class WorkspaceRepositoryImpl implements WorkspaceRepository {
  const WorkspaceRepositoryImpl(this._remote);
  final WorkspaceRemoteDataSource _remote;

  /// The one try/catch for the feature: API errors → typed failures.
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return right(await run());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  Future<Either<Failure, Unit>> _unit(Future<void> Function() run) => _guard(() async {
        await run();
        return unit;
      });

  @override
  Future<Either<Failure, WorkspaceAccess>> access() => _guard(_remote.access);
  @override
  Future<Either<Failure, TodayCounters>> today() => _guard(_remote.today);
  @override
  Future<Either<Failure, List<WorkTask>>> tasks({required bool mine, String due = 'open'}) =>
      _guard(() => _remote.tasks(mine: mine, due: due));
  @override
  Future<Either<Failure, WorkTask>> createTask({required String title, DateTime? dueDate, String? assigneeId}) =>
      _guard(() => _remote.createTask(title, dueDate, assigneeId));
  @override
  Future<Either<Failure, WorkTask>> setTaskStatus(String id, String status) =>
      _guard(() => _remote.setTaskStatus(id, status));
  @override
  Future<Either<Failure, List<Delivery>>> deliveries({required bool mine, required bool active}) =>
      _guard(() => _remote.deliveries(mine: mine, active: active));
  @override
  Future<Either<Failure, Delivery>> deliveryProgress(String id, String status,
          {String? note, GeoPoint? at, double? cash}) =>
      _guard(() => _remote.progress(id, status, note, at, cash: cash));
  @override
  Future<Either<Failure, Unit>> pingLocation(String id, GeoPoint at) => _unit(() => _remote.ping(id, at));
  @override
  Future<Either<Failure, Delivery>> assignCourier(String id, String? courierUserId) =>
      _guard(() => _remote.assign(id, courierUserId));
  @override
  Future<Either<Failure, AttendanceToday>> attendanceToday() => _guard(_remote.attendanceToday);
  @override
  Future<Either<Failure, List<AttendanceDay>>> myAttendance(DateTime from, DateTime to) =>
      _guard(() => _remote.myAttendance(from, to));
  @override
  Future<Either<Failure, Unit>> clockIn(GeoPoint? at, {bool? remote}) =>
      _unit(() => _remote.clockIn(at, remote: remote));
  @override
  Future<Either<Failure, Unit>> clockOut() => _unit(_remote.clockOut);
  @override
  Future<Either<Failure, List<LeaveRequest>>> leave() => _guard(_remote.leave);
  @override
  Future<Either<Failure, List<LeaveRequest>>> pendingLeave() => _guard(() => _remote.leave(status: 'pending'));
  @override
  Future<Either<Failure, Unit>> requestLeave(
          {required String kind, required DateTime start, required DateTime end, String? reason}) =>
      _unit(() => _remote.requestLeave(kind, start, end, reason));
  @override
  Future<Either<Failure, Unit>> decideLeave(String id, bool approve) => _unit(() => _remote.decideLeave(id, approve));
  @override
  Future<Either<Failure, List<TeamMember>>> team() => _guard(_remote.team);
  @override
  Future<Either<Failure, String>> createEmployee(
          {required String name, required String email, required WorkRole role, String? jobTitle}) =>
      _guard(() => _remote.createEmployee(name, email, role, jobTitle));

  @override
  Future<Either<Failure, Unit>> cancelLeave(String id) => _unit(() => _remote.cancelLeave(id));

  @override
  Future<Either<Failure, MyHr>> myHr() => _guard(_remote.myHr);

  @override
  Future<Either<Failure, String>> documentUrl(String id) => _guard(() => _remote.documentUrl(id));

  @override
  Future<Either<Failure, HrGoal>> goalProgress(String id, int progress) =>
      _guard(() => _remote.goalProgress(id, progress));
}

/// One-shot device position for geofenced check-in and delivery proof.
/// Returns null when location is off or permission is refused — the server then
/// explains that the workplace needs a location.
class DeviceLocationRepository implements LocationRepository {
  const DeviceLocationRepository();

  @override
  Future<GeoPoint?> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      LocationPermission p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return null;
      final Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)),
      );
      return GeoPoint(pos.latitude, pos.longitude);
    } catch (_) {
      return null;
    }
  }
}
