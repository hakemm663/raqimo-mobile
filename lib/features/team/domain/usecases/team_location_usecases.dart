import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/team_location.dart';
import '../repositories/team_location_repository.dart';

class GetTeamOverview implements UseCase<TeamOverview, NoParams> {
  const GetTeamOverview(this._r);
  final TeamLocationRepository _r;
  @override
  Future<Either<Failure, TeamOverview>> call(NoParams _) => _r.overview();
}

class GetTeamLocations implements UseCase<List<TeamMemberLocation>, NoParams> {
  const GetTeamLocations(this._r);
  final TeamLocationRepository _r;
  @override
  Future<Either<Failure, List<TeamMemberLocation>>> call(NoParams _) =>
      _r.teamLocations();
}

class GetCompanyGeofence implements UseCase<CompanyGeofence?, NoParams> {
  const GetCompanyGeofence(this._r);
  final TeamLocationRepository _r;
  @override
  Future<Either<Failure, CompanyGeofence?>> call(NoParams _) => _r.geofence();
}

/// Radius is clamped to the backend's 30..5000 m before it is sent.
class SetCompanyGeofence implements UseCase<CompanyGeofence?, ({double lat, double lng, int radiusM})> {
  const SetCompanyGeofence(this._r);
  final TeamLocationRepository _r;
  static const int minRadiusM = 30;
  static const int maxRadiusM = 5000;
  @override
  Future<Either<Failure, CompanyGeofence?>> call(({double lat, double lng, int radiusM}) p) =>
      _r.setGeofence(lat: p.lat, lng: p.lng, radiusM: p.radiusM.clamp(minRadiusM, maxRadiusM));
}

/// Sends a login invitation to an existing employee.
/// No body — the backend reads the email from the employee record.
class InviteEmployee implements UseCase<Unit, String> {
  const InviteEmployee(this._r);
  final TeamLocationRepository _r;
  @override
  Future<Either<Failure, Unit>> call(String employeeId) =>
      _r.inviteEmployee(employeeId);
}
