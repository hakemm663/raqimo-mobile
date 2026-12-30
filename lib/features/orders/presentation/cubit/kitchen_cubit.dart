import 'dart:async';

import 'package:fpdart/fpdart.dart' show Either, left, right;

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/orders_repository.dart' show OrderBatch;
import '../../domain/usecases/order_usecases.dart';

class KitchenView {
  const KitchenView(this.orders,
      {required this.canWrite,
      required this.checkedAt,
      this.moves = const <String, bool>{},
      this.lost = false,
      this.error});

  /// Oldest first.
  final List<CommerceOrder> orders;
  final bool canWrite;

  /// When the server last answered.
  final DateTime checkedAt;

  /// Orders on their way to the next step: true while it can be taken back,
  /// false once the server is asked.
  final Map<String, bool> moves;

  /// The last look failed, so new orders may be missing.
  final bool lost;

  /// Why the last tap did not work. Told once.
  final Failure? error;

  List<CommerceOrder> at(OrderStatus s) => <CommerceOrder>[
        for (final CommerceOrder o in orders)
          if (o.status == s) o,
      ];
}

/// The server only moves an order forward. A wrong tap can be undone because
/// the tap waits here for [undoFor] before it is sent.
class KitchenCubit extends LoadCubit<KitchenView> {
  KitchenCubit(this._getOrders, this._changeStatus, super.access);
  final GetOrders _getOrders;
  final ChangeOrderStatus _changeStatus;

  static const Duration undoFor = Duration(seconds: 5);

  final Map<String, (CommerceOrder, Timer)> _waiting = <String, (CommerceOrder, Timer)>{};
  final Set<String> _sending = <String>{};

  KitchenView? get _view => switch (state) { LoadDone<KitchenView>(:final KitchenView data) => data, _ => null };

  Map<String, bool> get _moves => <String, bool>{
        for (final String id in _waiting.keys) id: true,
        for (final String id in _sending) id: false,
      };

  @override
  Future<Either<Failure, KitchenView>> fetch(WorkspaceAccess? access) async {
    final Either<Failure, OrderBatch> r = await _getOrders(OrdersView.toPrepare);
    final KitchenView? old = _view;
    return r.fold(
      (Failure f) => old == null
          ? left(f)
          : right(KitchenView(old.orders, canWrite: old.canWrite, checkedAt: old.checkedAt, moves: _moves, lost: true)),
      (OrderBatch b) {
        // Somebody else moved or cancelled it in the meantime.
        _waiting.removeWhere((String id, (CommerceOrder, Timer) w) {
          final bool gone = !b.orders.any((CommerceOrder o) => o.id == id && o.status == w.$1.status);
          if (gone) w.$2.cancel();
          return gone;
        });
        return right(KitchenView(b.orders,
            canWrite: access?.canWrite('orders') ?? old?.canWrite ?? false, checkedAt: DateTime.now(), moves: _moves));
      },
    );
  }

  void next(CommerceOrder o) {
    if (_view == null || o.status.next == null || _moves.containsKey(o.id)) return;
    _waiting[o.id] = (o, Timer(undoFor, () => unawaited(_send(o.id))));
    _show();
  }

  void undo(String id) {
    _waiting.remove(id)?.$2.cancel();
    _show();
  }

  /// Sends what still waits: the screen closes or the phone is put away.
  void flush() {
    for (final String id in _waiting.keys.toList()) {
      unawaited(_send(id));
    }
  }

  Future<void> _send(String id) async {
    final (CommerceOrder, Timer)? w = _waiting.remove(id);
    if (w == null) return;
    w.$2.cancel();
    _sending.add(id);
    _show();
    final Either<Failure, CommerceOrder> r = await _changeStatus(id, w.$1.status.next!);
    _sending.remove(id);
    if (isClosed) return;
    r.fold(
      (Failure f) => _show(error: f),
      (CommerceOrder moved) => _show(moved: moved),
    );
    // Also after an error: the answer may be lost while the order did move.
    await load(quiet: true);
  }

  void _show({CommerceOrder? moved, Failure? error}) {
    final KitchenView? v = _view;
    if (v == null || isClosed) return;
    emit(LoadDone<KitchenView>(KitchenView(
      <CommerceOrder>[for (final CommerceOrder o in v.orders) o.id == moved?.id ? moved! : o],
      canWrite: v.canWrite,
      checkedAt: v.checkedAt,
      moves: _moves,
      lost: v.lost,
      error: error,
    )));
  }

  @override
  Future<void> close() {
    flush();
    return super.close();
  }
}
