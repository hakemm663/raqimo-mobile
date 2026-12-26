import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/delivery_detail.dart';
import '../entities/new_delivery.dart';
import '../repositories/delivery_detail_repository.dart';

class CreateDelivery implements UseCase<DeliveryDetail, NewDelivery> {
  const CreateDelivery(this._r);
  final DeliveryDetailRepository _r;
  @override
  Future<Either<Failure, DeliveryDetail>> call(NewDelivery p) => p.isComplete
      ? _r.create(p)
      : Future<Either<Failure, DeliveryDetail>>.value(left(const ValidationFailure('address')));
}

class GetDeliveryDetail implements UseCase<DeliveryDetail, String> {
  const GetDeliveryDetail(this._r);
  final DeliveryDetailRepository _r;
  @override
  Future<Either<Failure, DeliveryDetail>> call(String id) => _r.detail(id);
}

class AssignDelivery
    implements UseCase<DeliveryDetail, ({String id, String? courierUserId})> {
  const AssignDelivery(this._r);
  final DeliveryDetailRepository _r;
  @override
  Future<Either<Failure, DeliveryDetail>> call(
      ({String id, String? courierUserId}) p) =>
      _r.assign(p.id, p.courierUserId);
}

class ProgressDelivery
    implements
        UseCase<
            DeliveryDetail,
            ({
              String id,
              DeliveryProgressStatus status,
              String? proofNote,
              String? failureReason,
              GeoPoint? at,
            })> {
  const ProgressDelivery(this._r);
  final DeliveryDetailRepository _r;
  @override
  Future<Either<Failure, DeliveryDetail>> call(
      ({
        String id,
        DeliveryProgressStatus status,
        String? proofNote,
        String? failureReason,
        GeoPoint? at,
      }) p) {
    if (p.status == DeliveryProgressStatus.failed &&
        (p.failureReason?.trim().isEmpty ?? true)) {
      return Future.value(left(const ValidationFailure('failureReason')));
    }
    return _r.progress(
      p.id,
      p.status,
      proofNote: p.proofNote?.trim(),
      failureReason: p.failureReason?.trim(),
      at: p.at,
    );
  }
}
