import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/usecases/usecase.dart';
import 'package:raqimo/features/team/domain/entities/team_location.dart';
import 'package:raqimo/features/team/domain/repositories/team_location_repository.dart';
import 'package:raqimo/features/team/domain/usecases/team_location_usecases.dart';
import 'package:raqimo/features/team/presentation/cubit/team_location_cubit.dart';

// ---------------------------------------------------------------------------
// Hand-made fake repository
// ---------------------------------------------------------------------------

class _FakeTeamLocationRepo implements TeamLocationRepository {
  List<TeamMemberLocation>? result;
  Failure? failure;
  Failure? inviteFailure;
  final List<String> invitedIds = <String>[];

  @override
  Future<Either<Failure, List<TeamMemberLocation>>> teamLocations() async =>
      failure != null ? left(failure!) : right(result ?? <TeamMemberLocation>[]);

  @override
  Future<Either<Failure, Unit>> inviteEmployee(String employeeId) async {
    invitedIds.add(employeeId);
    return inviteFailure != null ? left(inviteFailure!) : right(unit);
  }

  @override
  Future<Either<Failure, TeamOverview>> overview() async =>
      right(const TeamOverview(activeEmployees: 0, pendingLeave: 0, directory: <TeamDirectoryEntry>[]));

  @override
  Future<Either<Failure, CompanyGeofence?>> geofence() async => right(null);

  @override
  Future<Either<Failure, CompanyGeofence?>> setGeofence({
    required double lat,
    required double lng,
    required int radiusM,
  }) async =>
      right(CompanyGeofence(lat: lat, lng: lng, radiusM: radiusM));
}

TeamMemberLocation _loc(String userId) => TeamMemberLocation(
      userId: userId,
      lat: 30.0,
      lng: 31.0,
      clockInAt: DateTime(2026, 12, 24, 10),
    );

void main() {
  group('TeamLocationCubit.load', () {
    test('emits TeamLocationLoaded on success', () async {
      final _FakeTeamLocationRepo repo = _FakeTeamLocationRepo()
        ..result = <TeamMemberLocation>[_loc('u1'), _loc('u2')];
      final TeamLocationCubit cubit = TeamLocationCubit(GetTeamLocations(repo));
      await cubit.load();
      expect(cubit.state, isA<TeamLocationLoaded>());
      expect((cubit.state as TeamLocationLoaded).locations.length, 2);
      await cubit.close();
    });

    test('emits TeamLocationEmpty when list is empty', () async {
      final _FakeTeamLocationRepo repo = _FakeTeamLocationRepo()
        ..result = <TeamMemberLocation>[];
      final TeamLocationCubit cubit = TeamLocationCubit(GetTeamLocations(repo));
      await cubit.load();
      expect(cubit.state, isA<TeamLocationEmpty>());
      await cubit.close();
    });

    test('emits TeamLocationFailed on network error', () async {
      final _FakeTeamLocationRepo repo = _FakeTeamLocationRepo()
        ..failure = const NetworkFailure();
      final TeamLocationCubit cubit = TeamLocationCubit(GetTeamLocations(repo));
      await cubit.load();
      expect(cubit.state, isA<TeamLocationFailed>());
      await cubit.close();
    });
  });

  group('InviteCubit — no body, only employeeId', () {
    test('invite sends only employeeId (no email/role body)', () async {
      final _FakeTeamLocationRepo repo = _FakeTeamLocationRepo();
      final InviteCubit cubit = InviteCubit(InviteEmployee(repo));
      final bool ok = await cubit.invite('emp-42');
      expect(ok, isTrue);
      expect(repo.invitedIds, equals(<String>['emp-42']));
      expect(cubit.state, isA<InviteDone>());
      await cubit.close();
    });

    test('invite emits InviteFailed on error', () async {
      final _FakeTeamLocationRepo repo = _FakeTeamLocationRepo()
        ..inviteFailure = const ServerFailure();
      final InviteCubit cubit = InviteCubit(InviteEmployee(repo));
      final bool ok = await cubit.invite('emp-1');
      expect(ok, isFalse);
      expect(cubit.state, isA<InviteFailed>());
      await cubit.close();
    });

    test('double-submit guard: second invite while Busy returns false', () async {
      final _FakeTeamLocationRepo repo = _FakeTeamLocationRepo();
      final InviteCubit cubit = InviteCubit(InviteEmployee(repo));
      // ignore: invalid_use_of_protected_member
      cubit.emit(const InviteBusy());
      final bool result = await cubit.invite('emp-1');
      expect(result, isFalse);
      await cubit.close();
    });

    test('reset returns to Idle', () async {
      final _FakeTeamLocationRepo repo = _FakeTeamLocationRepo();
      final InviteCubit cubit = InviteCubit(InviteEmployee(repo));
      await cubit.invite('emp-1');
      cubit.reset();
      expect(cubit.state, isA<InviteIdle>());
      await cubit.close();
    });
  });

  group('GetTeamLocations use case', () {
    test('passes through repo result', () async {
      final _FakeTeamLocationRepo repo = _FakeTeamLocationRepo()
        ..result = <TeamMemberLocation>[_loc('u1')];
      final GetTeamLocations uc = GetTeamLocations(repo);
      final Either<Failure, List<TeamMemberLocation>> r =
          await uc(const NoParams());
      expect(r.isRight(), isTrue);
      expect(r.getOrElse((_) => <TeamMemberLocation>[]).length, 1);
    });
  });
}
