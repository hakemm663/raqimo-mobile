import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/domain/usecases/workspace_usecases.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/orders_repository.dart';
import '../../domain/usecases/order_usecases.dart';

sealed class OrdersState {
  const OrdersState();
}

final class OrdersLoading extends OrdersState {
  const OrdersLoading();
}

final class OrdersFailed extends OrdersState {
  const OrdersFailed(this.failure);
  final Failure failure;
}

final class OrdersLoaded extends OrdersState {
  const OrdersLoaded(this.orders, {this.hasMore = false, this.canWrite = false, this.busyId, this.error});
  final List<CommerceOrder> orders;
  final bool hasMore;
  final bool canWrite;

  /// The order being moved to its next step.
  final String? busyId;
  final Failure? error;
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._orders, this._search, this._access, this._changeStatus, {GetOrders? saved})
      : _saved = saved,
        super(const OrdersLoading());
  final GetOrders _orders;
  final SearchOrders _search;
  final GetWorkspaceAccess _access;
  final ChangeOrderStatus _changeStatus;

  /// Answers from the copy on the device.
  final GetOrders? _saved;

  OrdersView view = OrdersView.toPrepare;
  String query = '';
  bool _canWrite = false;
  bool _knowsAccess = false;

  /// Only the newest request may answer.
  int _run = 0;

  void show(OrdersView value) {
    if (value == view && query.isEmpty) return;
    view = value;
    query = '';
    load();
  }

  void search(String text) {
    if (text.trim() == query) return;
    query = text.trim();
    load();
  }

  Future<void> load({bool quiet = false}) async {
    final int run = ++_run;
    if (!quiet || state is! OrdersLoaded) {
      emit(const OrdersLoading());
      if (query.isEmpty) {
        final OrderBatch? saved = (await _saved?.call(view))?.toNullable();
        if (isClosed || run != _run) return;
        if (saved != null && saved.orders.isNotEmpty) emit(OrdersLoaded(saved.orders, canWrite: _canWrite));
      }
    }
    final (Either<Failure, OrderBatch> page, _) =
        await (query.isEmpty ? _orders(view) : _search(query), _loadAccess()).wait;
    if (isClosed || run != _run) return;
    final OrdersState now = state;
    emit(page.fold(
      (Failure f) => now is OrdersLoaded
          ? OrdersLoaded(now.orders, hasMore: now.hasMore, canWrite: _canWrite, error: quiet ? null : f)
          : OrdersFailed(f),
      (OrderBatch p) => OrdersLoaded(p.orders, hasMore: p.hasMore && query.isEmpty, canWrite: _canWrite),
    ));
  }

  Future<void> _loadAccess() async {
    if (_knowsAccess) return;
    (await _access(const NoParams())).map((WorkspaceAccess a) {
      _knowsAccess = true;
      _canWrite = a.canWrite('orders');
    });
  }

  /// The next page of a closed list.
  Future<void> loadOlder() async {
    final OrdersState s = state;
    if (s is! OrdersLoaded || !s.hasMore) return;
    final int run = ++_run;
    final Either<Failure, OrderBatch> r = await _orders(view, offset: s.orders.length);
    if (isClosed || run != _run) return;
    emit(r.fold(
      (Failure f) => OrdersLoaded(s.orders, hasMore: true, canWrite: _canWrite, error: f),
      (OrderBatch p) =>
          OrdersLoaded(<CommerceOrder>[...s.orders, ...p.orders], hasMore: p.hasMore, canWrite: _canWrite),
    ));
  }

  Future<bool> move(CommerceOrder order, OrderStatus to) async {
    final OrdersState s = state;
    if (s is! OrdersLoaded || s.busyId != null) return false;
    emit(OrdersLoaded(s.orders, hasMore: s.hasMore, canWrite: _canWrite, busyId: order.id));
    final Either<Failure, CommerceOrder> r = await _changeStatus(order.id, to);
    if (isClosed) return false;
    final OrdersState now = state;
    final List<CommerceOrder> list = now is OrdersLoaded ? now.orders : s.orders;
    return r.fold((Failure f) {
      emit(OrdersLoaded(list, hasMore: s.hasMore, canWrite: _canWrite, error: f));
      return false;
    }, (CommerceOrder moved) {
      final bool stays = query.isNotEmpty || view.statuses.isEmpty || view.statuses.contains(moved.status);
      emit(OrdersLoaded(<CommerceOrder>[
        for (final CommerceOrder o in list)
          if (o.id != moved.id) o else if (stays) moved,
      ], hasMore: s.hasMore, canWrite: _canWrite));
      return true;
    });
  }
}
