import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/delivery_detail.dart';
import '../entities/new_delivery.dart';

abstract interface class DeliveryDetailRepository {
  /// POST /deliveries
  Future<Either<Failure, DeliveryDetail>> create(NewDelivery delivery);

  /// GET /deliveries/{id}
  Future<Either<Failure, DeliveryDetail>> detail(String id);

  /// POST /deliveries/{id}/assign — set or unset courier.
  Future<Either<Failure, DeliveryDetail>> assign(String id, String? courierUserId);

  /// POST /deliveries/{id}/progress — full progress DTO.
  Future<Either<Failure, DeliveryDetail>> progress(
    String id,
    DeliveryProgressStatus status, {
    String? proofNote,
    String? failureReason,
    GeoPoint? at,
  });
}
