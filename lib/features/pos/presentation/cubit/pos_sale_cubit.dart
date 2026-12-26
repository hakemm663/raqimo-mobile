import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failures.dart';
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

  /// Does nothing while a sale is on its way or waits to be confirmed.
  Future<void> sell(PosSaleParams params) async {
    if (state is PosSaleSending || state is PosSalePaymentUnconfirmed) return;
    emit(const PosSaleSending());
    final Either<Failure, String> order = await _createOrder(params);
    if (isClosed) return;
    await order.fold(
      (Failure f) async => emit(f is NetworkFailure ? const PosSaleOrderUnknown() : PosSaleError(f)),
      (String id) => _bill(id, params),
    );
  }

  /// Asks again for the same order; never makes a new one.
  Future<void> retryCheckout() async {
    final PosSaleState s = state;
    if (s is! PosSalePaymentUnconfirmed) return;
    emit(const PosSaleSending());
    // The first try may have reached the server: then the invoice exists.
    final SaleReceipt? done = (await _receipt(s.orderId)).toNullable();
    if (isClosed) return;
    if (done?.invoiceNumber != null) {
      emit(PosSaleSuccess(orderId: s.orderId, params: s.originalParams, receipt: done));
    } else {
      await _bill(s.orderId, s.originalParams);
    }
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
    final SaleReceipt? receipt = (await _receipt(orderId)).toNullable();
    if (!isClosed) emit(PosSaleSuccess(orderId: orderId, params: p, receipt: receipt, exchange: swap));
  }

  void reset() => emit(const PosSaleIdle());
}
