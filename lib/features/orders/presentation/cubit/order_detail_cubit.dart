import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/domain/usecases/workspace_usecases.dart';
import '../../domain/entities/checkout_params.dart';
import '../../domain/entities/order.dart';
import '../../domain/usecases/order_usecases.dart';

sealed class OrderDetailState {
  const OrderDetailState();
}

final class OrderDetailLoading extends OrderDetailState {
  const OrderDetailLoading();
}

final class OrderDetailFailed extends OrderDetailState {
  const OrderDetailFailed(this.failure);
  final Failure failure;
}

/// What this person may do with the order.
typedef OrderRights = ({bool write, bool deliver, bool openInvoice});

final class OrderDetailLoaded extends OrderDetailState {
  const OrderDetailLoaded(this.order, this.rights, {this.busy = false, this.error});
  final CommerceOrder order;
  final OrderRights rights;
  final bool busy;
  final Failure? error;
}

class OrderDetailCubit extends Cubit<OrderDetailState> {
  OrderDetailCubit(this._getOrder, this._access, this._changeStatus, this._checkout)
      : super(const OrderDetailLoading());
  final GetOrder _getOrder;
  final GetWorkspaceAccess _access;
  final ChangeOrderStatus _changeStatus;
  final CheckoutOrder _checkout;

  String _id = '';

  Future<void> load(String id) {
    _id = id;
    emit(const OrderDetailLoading());
    return refresh();
  }

  Future<void> refresh() async {
    final (Either<Failure, CommerceOrder> order, Either<Failure, WorkspaceAccess> access) =
        await (_getOrder(_id), _access(const NoParams())).wait;
    if (isClosed) return;
    final OrderDetailState now = state;
    if (now is OrderDetailLoaded && now.busy) return;
    final OrderRights rights = access.fold(
      (_) => now is OrderDetailLoaded ? now.rights : (write: false, deliver: false, openInvoice: false),
      (WorkspaceAccess a) => (
        write: a.canWrite('orders'),
        deliver: a.canWrite('deliveries') && a.role != WorkRole.courier,
        openInvoice: a.can('invoices'),
      ),
    );
    emit(order.fold(
      (Failure f) => now is OrderDetailLoaded ? OrderDetailLoaded(now.order, rights) : OrderDetailFailed(f),
      (CommerceOrder o) => OrderDetailLoaded(o, rights),
    ));
  }

  Future<bool> move(OrderStatus to) => _act((CommerceOrder o) => _changeStatus(o.id, to));

  Future<bool> payNow(String method) =>
      _act((CommerceOrder o) => _checkout(CheckoutParams.paidNow(o.id, method: method)));

  Future<bool> payLater() => _act((CommerceOrder o) => _checkout(CheckoutParams.payLater(o.id)));

  Future<bool> _act(Future<Either<Failure, CommerceOrder>> Function(CommerceOrder) action) async {
    final OrderDetailState s = state;
    if (s is! OrderDetailLoaded || s.busy) return false;
    emit(OrderDetailLoaded(s.order, s.rights, busy: true));
    final Either<Failure, CommerceOrder> r = await action(s.order);
    if (isClosed) return false;
    emit(r.fold(
      (Failure f) => OrderDetailLoaded(s.order, s.rights, error: f),
      (CommerceOrder o) => OrderDetailLoaded(o, s.rights),
    ));
    return r.isRight();
  }
}
