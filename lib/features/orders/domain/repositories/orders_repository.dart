import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/checkout_params.dart';
import '../entities/create_order_params.dart';
import '../entities/order.dart';

typedef OrderBatch = ({List<CommerceOrder> orders, bool hasMore});

abstract interface class OrdersRepository {
  Future<Either<Failure, OrderBatch>> getOrders(OrdersView view, {int offset = 0});

  /// Finds orders of any status by their number or notes.
  Future<Either<Failure, OrderBatch>> searchOrders(String text);
  Future<Either<Failure, CommerceOrder>> getOrder(String id);
  Future<Either<Failure, CommerceOrder>> createOrder(CreateOrderParams params);
  Future<Either<Failure, CommerceOrder>> changeStatus(String orderId, OrderStatus status);

  /// Returns the order with its new invoice.
  Future<Either<Failure, CommerceOrder>> checkout(CheckoutParams params);
}
