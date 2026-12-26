import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/team/domain/entities/team_location.dart';
import 'package:raqimo/features/team/domain/repositories/team_location_repository.dart';
import 'package:raqimo/features/team/domain/usecases/team_location_usecases.dart';
import 'package:raqimo/features/team/presentation/cubit/team_board_cubit.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

class _Fake implements TeamLocationRepository, WorkspaceRepository, LocationRepository {
  _Fake({this.overviewData, this.failOverview = false, this.position});
  TeamOverview? overviewData;
  bool failOverview;
  CompanyGeofence? geofenceData;
  GeoPoint? position;
  List<LeaveRequest> leaveData = const <LeaveRequest>[];
  List<TeamMemberLocation> locationsData = const <TeamMemberLocation>[];
  final List<({String id, bool approve})> decided = <({String id, bool approve})>[];
  ({double lat, double lng, int radiusM})? savedGeofence;

  @override
  Future<Either<Failure, TeamOverview>> overview() async => failOverview
      ? left(const ServerFailure())
      : right(
          overviewData ?? const TeamOverview(activeEmployees: 0, pendingLeave: 0, directory: <TeamDirectoryEntry>[]));

  @override
  Future<Either<Failure, List<TeamMemberLocation>>> teamLocations() async => right(locationsData);

  @override
  Future<Either<Failure, CompanyGeofence?>> geofence() async => right(geofenceData);

  @override
  Future<Either<Failure, CompanyGeofence?>> setGeofence(
      {required double lat, required double lng, required int radiusM}) async {
    savedGeofence = (lat: lat, lng: lng, radiusM: radiusM);
    return right(CompanyGeofence(lat: lat, lng: lng, radiusM: radiusM));
  }

  @override
  Future<Either<Failure, List<LeaveRequest>>> leave() async => right(leaveData);

  @override
  Future<Either<Failure, Unit>> decideLeave(String id, bool approve) async {
    decided.add((id: id, approve: approve));
    return right(unit);
  }

  @override
  Future<Either<Failure, String>> createEmployee(
          {required String name, required String email, required WorkRole role, String? jobTitle}) async =>
      right('emp-new');

  @override
  Future<GeoPoint?> current() async => position;

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

TeamBoardCubit _cubit(_Fake f) => TeamBoardCubit(
      GetTeamOverview(f),
      GetLeave(f),
      GetTeamLocations(f),
      GetCompanyGeofence(f),
      DecideLeave(f),
      CreateEmployee(f),
      SetCompanyGeofence(f),
      GetCurrentPosition(f),
    );

TeamDirectoryEntry _entry(String id, TeamState s) => TeamDirectoryEntry(id: id, fullName: id, state: s);

void main() {
  group('teamStateFrom', () {
    test('maps the server strings, unknown falls back to notIn', () {
      expect(teamStateFrom('present'), TeamState.present);
      expect(teamStateFrom('late'), TeamState.late);
      expect(teamStateFrom('checked_out'), TeamState.checkedOut);
      expect(teamStateFrom('on_leave'), TeamState.onLeave);
      expect(teamStateFrom(null), TeamState.notIn);
      expect(teamStateFrom('weird'), TeamState.notIn);
    });
  });

  test('TeamOverview.countOf counts per state from the directory', () {
    final TeamOverview o = TeamOverview(activeEmployees: 3, pendingLeave: 1, directory: <TeamDirectoryEntry>[
      _entry('a', TeamState.present),
      _entry('b', TeamState.present),
      _entry('c', TeamState.late),
    ]);
    expect(o.countOf(TeamState.present), 2);
    expect(o.countOf(TeamState.late), 1);
    expect(o.countOf(TeamState.onLeave), 0);
  });

  group('TeamBoardCubit.load', () {
    test('emits Loaded with only pending leave kept', () async {
      final _Fake f = _Fake(
          overviewData: const TeamOverview(activeEmployees: 1, pendingLeave: 1, directory: <TeamDirectoryEntry>[]))
        ..leaveData = <LeaveRequest>[
          LeaveRequest(
              id: 'p', userId: 'u', kind: 'annual', start: DateTime(2027), end: DateTime(2027), status: 'pending'),
          LeaveRequest(
              id: 'a', userId: 'u', kind: 'sick', start: DateTime(2027), end: DateTime(2027), status: 'approved'),
        ];
      final TeamBoardCubit c = _cubit(f);
      await c.load();
      expect(c.state, isA<TeamBoardLoaded>());
      final TeamBoardLoaded s = c.state as TeamBoardLoaded;
      expect(s.data.pendingLeave.map((LeaveRequest r) => r.id), <String>['p']);
      await c.close();
    });

    test('overview failure takes the whole page down', () async {
      final TeamBoardCubit c = _cubit(_Fake(failOverview: true));
      await c.load();
      expect(c.state, isA<TeamBoardFailed>());
      await c.close();
    });
  });

  test('decide calls DecideLeave and reloads', () async {
    final _Fake f =
        _Fake(overviewData: const TeamOverview(activeEmployees: 0, pendingLeave: 0, directory: <TeamDirectoryEntry>[]));
    final TeamBoardCubit c = _cubit(f);
    await c.load();
    final bool ok = await c.decide('lr1', true);
    expect(ok, isTrue);
    expect(f.decided, <({String id, bool approve})>[(id: 'lr1', approve: true)]);
    await c.close();
  });

  group('setWorkplace reads the device position only here', () {
    test('no position → located false, nothing saved', () async {
      final _Fake f = _Fake(
          overviewData: const TeamOverview(activeEmployees: 0, pendingLeave: 0, directory: <TeamDirectoryEntry>[]));
      final TeamBoardCubit c = _cubit(f);
      await c.load();
      final SetWorkplaceResult r = await c.setWorkplace(100);
      expect(r.located, isFalse);
      expect(f.savedGeofence, isNull);
      await c.close();
    });

    test('with a position → clamps radius and saves', () async {
      final _Fake f = _Fake(
        overviewData: const TeamOverview(activeEmployees: 0, pendingLeave: 0, directory: <TeamDirectoryEntry>[]),
        position: const GeoPoint(30.0, 31.0),
      );
      final TeamBoardCubit c = _cubit(f);
      await c.load();
      final SetWorkplaceResult r = await c.setWorkplace(10); // below the 30 m minimum
      expect(r.ok, isTrue);
      expect(f.savedGeofence?.radiusM, 30);
      await c.close();
    });
  });
}
