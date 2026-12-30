import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/checkout_params.dart';
import '../../domain/entities/create_order_params.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/orders_remote_data_source.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  const OrdersRepositoryImpl(this._remote);
  final OrdersRemoteDataSource _remote;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return right(await call());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderBatch>> getOrders(OrdersView view, {int offset = 0}) =>
      _guard(() => _remote.getOrders(view, offset: offset));

  @override
  Future<Either<Failure, OrderBatch>> searchOrders(String text) => _guard(() => _remote.searchOrders(text));

  @override
  Future<Either<Failure, CommerceOrder>> getOrder(String id) => _guard(() => _remote.getOrder(id));

  @override
  Future<Either<Failure, CommerceOrder>> createOrder(CreateOrderParams params, {required String clientKey}) =>
      _guard(() => _remote.createOrder(params, clientKey: clientKey));

  @override
  Future<Either<Failure, CommerceOrder>> changeStatus(String orderId, OrderStatus status) =>
      _guard(() => _remote.changeStatus(orderId, status));

  @override
  Future<Either<Failure, CommerceOrder>> checkout(CheckoutParams params) => _guard(() => _remote.checkout(params));
}
