import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../../../core/utils/send_once.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/pos_sale.dart';
import '../../domain/entities/sale_receipt.dart';
import '../../domain/repositories/pos_repository.dart';
import '../../domain/usecases/pos_usecases.dart';
import 'pos_sale_state.dart';

/// Sells the basket: make the order, bill it, read the receipt.
class PosSaleCubit extends Cubit<PosSaleState> {
  PosSaleCubit(this._createOrder, this._checkout, this._exchange, this._receipt) : super(const PosSaleIdle());

  final CreatePosOrder _createOrder;
  final CheckoutPosOrder _checkout;
  final RecordExchange _exchange;
  final GetPosReceipt _receipt;

  SendOnce _once = SendOnce();

  /// The order that was made but not billed yet, and its basket.
  ({String id, String basket})? _open;

  /// Does nothing while a sale is on its way or waits to be confirmed. The same
  /// basket after a refusal is the same order again.
  Future<void> sell(PosSaleParams params) async {
    if (state is PosSaleSending || state is PosSalePaymentUnconfirmed) return;
    emit(const PosSaleSending());
    if (_open case (:final String id, :final String basket) when basket == params.basket) return _bill(id, params);
    return _order(params);
  }

  /// Asks again for the same order; never makes a new one.
  Future<void> retryCheckout() async {
    final PosSaleState s = state;
    if (s is! PosSalePaymentUnconfirmed) return;
    emit(const PosSaleSending());
    final String? orderId = s.orderId;
    if (orderId == null) return _order(s.originalParams);
    // The first try may have reached the server: then the invoice exists.
    final SaleReceipt? done = (await _receipt(orderId)).toNullable();
    if (isClosed) return;
    if (done?.invoiceNumber != null) {
      _open = null;
      emit(PosSaleSuccess(orderId: orderId, params: s.originalParams, receipt: done));
    } else {
      await _bill(orderId, s.originalParams);
    }
  }

  Future<void> _order(PosSaleParams p) async {
    final Either<Failure, String> order = await _createOrder(p, clientKey: _once.keyFor(p.basket));
    _once.settle(order.getLeft().toNullable());
    if (isClosed) return;
    await order.fold(
      (Failure f) async => emit(f is NetworkFailure ? PosSalePaymentUnconfirmed(null, p) : PosSaleError(f)),
      (String id) {
        _open = (id: id, basket: p.basket);
        return _bill(id, p);
      },
    );
  }

  Future<void> _bill(String orderId, PosSaleParams p) async {
    PosExchange? swap;
    Failure? failure;
    if (p.exchange case final ExchangeDraft x) {
      (await _exchange(PosExchangeParams(
              returnOrderId: x.orderId,
              lines: x.lines,
              newOrderId: orderId,
              method: p.paymentMethod,
              reason: x.reason)))
          .fold((Failure f) => failure = f, (PosExchange e) => swap = e);
    } else {
      failure = (await _checkout(orderId, p)).getLeft().toNullable();
    }
    if (isClosed) return;
    if (failure case final Failure f) {
      emit(f is NetworkFailure ? PosSalePaymentUnconfirmed(orderId, p) : PosSaleError(f));
      return;
    }
    _open = null;
    final SaleReceipt? receipt = (await _receipt(orderId)).toNullable();
    if (!isClosed) emit(PosSaleSuccess(orderId: orderId, params: p, receipt: receipt, exchange: swap));
  }

  /// A new basket: nothing of the last one is asked for again.
  void reset() {
    _open = null;
    _once = SendOnce();
    emit(const PosSaleIdle());
  }
}
