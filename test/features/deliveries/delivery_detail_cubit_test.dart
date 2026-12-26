import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/deliveries/domain/entities/delivery_detail.dart';
import 'package:raqimo/features/deliveries/domain/entities/new_delivery.dart';
import 'package:raqimo/features/deliveries/domain/repositories/delivery_detail_repository.dart';
import 'package:raqimo/features/deliveries/domain/usecases/delivery_detail_usecases.dart';
import 'package:raqimo/features/deliveries/presentation/cubit/delivery_detail_cubit.dart';

// ---------------------------------------------------------------------------
// Hand-made fake repository
// ---------------------------------------------------------------------------

class _FakeDeliveryRepo implements DeliveryDetailRepository {
  DeliveryDetail? detailResult;
  Failure? detailFailure;
  DeliveryDetail? progressResult;
  Failure? progressFailure;
  Failure? assignFailure;

  NewDelivery? created;
  @override
  Future<Either<Failure, DeliveryDetail>> create(NewDelivery delivery) async {
    created = delivery;
    return right(detailResult!);
  }

  @override
  Future<Either<Failure, DeliveryDetail>> detail(String id) async =>
      detailFailure != null ? left(detailFailure!) : right(detailResult!);

  @override
  Future<Either<Failure, DeliveryDetail>> assign(String id, String? courierUserId) async =>
      assignFailure != null ? left(assignFailure!) : right(detailResult!);

  @override
  Future<Either<Failure, DeliveryDetail>> progress(
    String id,
    DeliveryProgressStatus status, {
    String? proofNote,
    String? failureReason,
    GeoPoint? at,
  }) async =>
      progressFailure != null ? left(progressFailure!) : right(progressResult!);
}

DeliveryDetail _d(String id, {String status = 'pending'}) => DeliveryDetail(
      id: id,
      status: status,
    );

void main() {
  test('a new delivery needs an order or an address before it is sent', () async {
    final _FakeDeliveryRepo repo = _FakeDeliveryRepo()..detailResult = const DeliveryDetail(id: 'd', status: 'pending');
    expect((await CreateDelivery(repo)(const NewDelivery(address: '  '))).isLeft(), isTrue);
    expect(repo.created, isNull);
    expect((await CreateDelivery(repo)(const NewDelivery(orderId: 'o'))).isRight(), isTrue);
    expect(repo.created?.orderId, 'o');
  });

  group('DeliveryDetailCubit.load', () {
    test('emits Loaded on success', () async {
      final _FakeDeliveryRepo repo = _FakeDeliveryRepo()..detailResult = _d('1');
      final DeliveryDetailCubit cubit =
          DeliveryDetailCubit(GetDeliveryDetail(repo), AssignDelivery(repo), ProgressDelivery(repo));
      await cubit.load('1');
      expect(cubit.state, isA<DeliveryDetailLoaded>());
      await cubit.close();
    });

    test('emits Failed on repo error', () async {
      final _FakeDeliveryRepo repo = _FakeDeliveryRepo()
        ..detailFailure = const NetworkFailure();
      final DeliveryDetailCubit cubit =
          DeliveryDetailCubit(GetDeliveryDetail(repo), AssignDelivery(repo), ProgressDelivery(repo));
      await cubit.load('1');
      expect(cubit.state, isA<DeliveryDetailFailed>());
      await cubit.close();
    });
  });

  group('DeliveryDetailCubit.updateProgress', () {
    test('updates to in_transit and returns true', () async {
      final _FakeDeliveryRepo repo = _FakeDeliveryRepo()
        ..detailResult = _d('1')
        ..progressResult = _d('1', status: 'in_transit');
      final DeliveryDetailCubit cubit =
          DeliveryDetailCubit(GetDeliveryDetail(repo), AssignDelivery(repo), ProgressDelivery(repo));
      await cubit.load('1');
      final bool ok = await cubit.updateProgress('1', DeliveryProgressStatus.inTransit);
      expect(ok, isTrue);
      expect((cubit.state as DeliveryDetailLoaded).detail.status, equals('in_transit'));
      await cubit.close();
    });

    test('double-submit guard returns false when busy', () async {
      final _FakeDeliveryRepo repo = _FakeDeliveryRepo()..detailResult = _d('1');
      final DeliveryDetailCubit cubit =
          DeliveryDetailCubit(GetDeliveryDetail(repo), AssignDelivery(repo), ProgressDelivery(repo));
      await cubit.load('1');
      // ignore: invalid_use_of_protected_member
      cubit.emit(DeliveryDetailLoaded(_d('1'), busy: true));
      final bool result = await cubit.updateProgress('1', DeliveryProgressStatus.delivered);
      expect(result, isFalse);
      await cubit.close();
    });
  });

  group('ProgressDelivery use case validation', () {
    test('returns ValidationFailure when failed status has no reason', () async {
      final _FakeDeliveryRepo repo = _FakeDeliveryRepo()..progressResult = _d('1');
      final ProgressDelivery uc = ProgressDelivery(repo);
      final Either<Failure, DeliveryDetail> r = await uc((
        id: 'd1',
        status: DeliveryProgressStatus.failed,
        proofNote: null,
        failureReason: null,
        at: null,
      ));
      expect(r.isLeft(), isTrue);
      expect((r as Left).value, isA<ValidationFailure>());
    });

    test('passes when failed status has a reason', () async {
      final _FakeDeliveryRepo repo = _FakeDeliveryRepo()..progressResult = _d('1', status: 'failed');
      final ProgressDelivery uc = ProgressDelivery(repo);
      final Either<Failure, DeliveryDetail> r = await uc((
        id: 'd1',
        status: DeliveryProgressStatus.failed,
        proofNote: null,
        failureReason: 'No one home',
        at: null,
      ));
      expect(r.isRight(), isTrue);
    });
  });

  group('AssignDelivery', () {
    test('assign with null courierUserId (unassign) succeeds', () async {
      final _FakeDeliveryRepo repo = _FakeDeliveryRepo()..detailResult = _d('1');
      final AssignDelivery uc = AssignDelivery(repo);
      final Either<Failure, DeliveryDetail> r =
          await uc((id: '1', courierUserId: null));
      expect(r.isRight(), isTrue);
    });
  });
}
