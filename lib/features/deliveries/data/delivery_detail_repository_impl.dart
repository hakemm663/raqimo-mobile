import 'package:fpdart/fpdart.dart';
import '../../../core/api/backend_api_client.dart';
import '../../../core/error/api_failure.dart';
import '../../../core/error/failures.dart';
import '../domain/entities/delivery_detail.dart';
import '../domain/entities/new_delivery.dart';
import '../domain/repositories/delivery_detail_repository.dart';
import 'delivery_detail_remote_data_source.dart';

class DeliveryDetailRepositoryImpl implements DeliveryDetailRepository {
  const DeliveryDetailRepositoryImpl(this._remote);
  final DeliveryDetailRemoteDataSource _remote;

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
  Future<Either<Failure, DeliveryDetail>> create(NewDelivery delivery) =>
      _guard(() => _remote.create(delivery));

  @override
  Future<Either<Failure, DeliveryDetail>> detail(String id) =>
      _guard(() => _remote.detail(id));

  @override
  Future<Either<Failure, DeliveryDetail>> assign(
          String id, String? courierUserId) =>
      _guard(() => _remote.assign(id, courierUserId));

  @override
  Future<Either<Failure, DeliveryDetail>> progress(
    String id,
    DeliveryProgressStatus status, {
    String? proofNote,
    String? failureReason,
    GeoPoint? at,
  }) =>
      _guard(() => _remote.progress(id, status,
          proofNote: proofNote, failureReason: failureReason, at: at));
}
