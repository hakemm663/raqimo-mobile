import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/checkout_params.dart';
import '../entities/create_order_params.dart';
import '../entities/order.dart';
import '../repositories/orders_repository.dart';

class GetOrders {
  const GetOrders(this._repo);
  final OrdersRepository _repo;
  Future<Either<Failure, OrderBatch>> call(OrdersView view, {int offset = 0}) => _repo.getOrders(view, offset: offset);
}

class SearchOrders {
  const SearchOrders(this._repo);
  final OrdersRepository _repo;
  Future<Either<Failure, OrderBatch>> call(String text) => _repo.searchOrders(text);
}

class GetOrder {
  const GetOrder(this._repo);
  final OrdersRepository _repo;
  Future<Either<Failure, CommerceOrder>> call(String id) => _repo.getOrder(id);
}

class CreateOrder {
  const CreateOrder(this._repo);
  final OrdersRepository _repo;
  Future<Either<Failure, CommerceOrder>> call(CreateOrderParams params, {required String clientKey}) =>
      _repo.createOrder(params, clientKey: clientKey);
}

class ChangeOrderStatus {
  const ChangeOrderStatus(this._repo);
  final OrdersRepository _repo;
  Future<Either<Failure, CommerceOrder>> call(String orderId, OrderStatus status) =>
      _repo.changeStatus(orderId, status);
}

class CheckoutOrder {
  const CheckoutOrder(this._repo);
  final OrdersRepository _repo;
  Future<Either<Failure, CommerceOrder>> call(CheckoutParams params) => _repo.checkout(params);
}
