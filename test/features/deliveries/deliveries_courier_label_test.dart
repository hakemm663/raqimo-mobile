// Tests for DeliveriesCubit.courierLabel: name resolution from the team list.
//
// Spec:
//  - courierId u1 + team member u1 "Omar"  → shows "Omar"
//  - courierId not in team                 → shows the fallback ("Courier assigned"), not the id

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/features/workspace/presentation/cubit/workspace_cubits.dart';

// ---------------------------------------------------------------------------
// Minimal fake repository
// ---------------------------------------------------------------------------

class _FakeRepo implements WorkspaceRepository, LocationRepository {
  _FakeRepo({this.teamMembers = const <TeamMember>[]});
  final List<TeamMember> teamMembers;

  @override
  Future<Either<Failure, List<Delivery>>> deliveries({
    required bool mine,
    required bool active,
  }) async =>
      right(const <Delivery>[]);

  @override
  Future<Either<Failure, List<TeamMember>>> team() async =>
      right(teamMembers);

  @override
  Future<Either<Failure, Delivery>> assignCourier(
          String id, String? courierUserId) async =>
      right(const Delivery(id: '1', status: 'assigned'));

  @override
  Future<Either<Failure, Unit>> pingLocation(String id, GeoPoint at) async =>
      right(unit);

  @override
  Future<GeoPoint?> current() async => null;

  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnimplementedError('${i.memberName}');
}

// ---------------------------------------------------------------------------
// Helper to build a cubit backed by a fake repo
// ---------------------------------------------------------------------------

DeliveriesCubit _cubit(List<TeamMember> teamMembers) {
  final _FakeRepo r = _FakeRepo(teamMembers: teamMembers);
  return DeliveriesCubit(
    GetDeliveries(r),
    UpdateDeliveryProgress(r),
    PingDeliveryLocation(r),
    GetCurrentPosition(r),
    AssignCourier(r),
    GetTeam(r),
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('DeliveriesCubit.courierLabel', () {
    test('returns the display name when courierId matches a team member', () async {
      const TeamMember omar = TeamMember(
        userId: 'u1',
        role: WorkRole.courier,
        name: 'Omar',
      );
      final DeliveriesCubit cubit = _cubit(<TeamMember>[omar]);
      await cubit.load();

      expect(cubit.courierLabel('u1', 'Courier assigned'), equals('Omar'));
      await cubit.close();
    });

    test('returns the fallback when courierId is not in the team list', () async {
      final DeliveriesCubit cubit = _cubit(const <TeamMember>[]);
      await cubit.load();

      const String fallback = 'Courier assigned';
      expect(cubit.courierLabel('u-unknown', fallback), equals(fallback));
      // Must never expose the raw id.
      expect(cubit.courierLabel('u-unknown', fallback), isNot('u-unknown'));
      await cubit.close();
    });

    test('returns the fallback when courierId is null', () async {
      final DeliveriesCubit cubit = _cubit(const <TeamMember>[]);
      await cubit.load();

      expect(cubit.courierLabel(null, 'No courier'), equals('No courier'));
      await cubit.close();
    });
  });
}
