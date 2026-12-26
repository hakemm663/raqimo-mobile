import 'package:fpdart/fpdart.dart';
import '../../../core/api/backend_api_client.dart';
import '../../../core/error/api_failure.dart';
import '../../../core/error/failures.dart';
import '../domain/entities/team_location.dart';
import '../domain/repositories/team_location_repository.dart';
import 'team_location_remote_data_source.dart';

class TeamLocationRepositoryImpl implements TeamLocationRepository {
  const TeamLocationRepositoryImpl(this._remote);
  final TeamLocationRemoteDataSource _remote;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return right(await run());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, TeamOverview>> overview() => _guard(_remote.overview);

  @override
  Future<Either<Failure, List<TeamMemberLocation>>> teamLocations() =>
      _guard(_remote.teamLocations);

  @override
  Future<Either<Failure, CompanyGeofence?>> geofence() => _guard(_remote.geofence);

  @override
  Future<Either<Failure, CompanyGeofence?>> setGeofence({
    required double lat,
    required double lng,
    required int radiusM,
  }) =>
      _guard(() => _remote.setGeofence(lat: lat, lng: lng, radiusM: radiusM));

  @override
  Future<Either<Failure, Unit>> inviteEmployee(String employeeId) =>
      _guard(() async {
        await _remote.inviteEmployee(employeeId);
        return unit;
      });
}
