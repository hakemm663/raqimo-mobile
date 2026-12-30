import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/cart.dart';
import '../entities/cashier_review.dart';
import '../entities/pos_sale.dart';
import '../entities/pos_shift.dart';
import '../entities/sale_receipt.dart';

/// A POS sale is POST /commerce/orders (channel: pos) followed by
/// POST /commerce/orders/{id}/checkout. Both happen in two separate use cases
/// so the cubit can hold the orderId across a timeout and retry checkout only.
class PosSaleParams {
  /// Items — each must have description + quantity + unitPrice (CreateOrderDto).
  final List<({String description, int quantity, double unitPrice, String? productId})> items;
  final String paymentMethod; // cash | card | instapay | mobile_wallet | bank_transfer | other
  final double? discount;
  final String? customerId;

  /// The customer takes the goods and pays the invoice later.
  final bool payLater;

  /// Goods coming back pay for this sale first.
  final ExchangeDraft? exchange;

  /// For the receipt and the change: what the till asked for, and the cash
  /// handed over.
  final double due;
  final double? cashReceived;

  const PosSaleParams({
    required this.items,
    required this.paymentMethod,
    this.discount,
    this.customerId,
    this.payLater = false,
    this.exchange,
    this.due = 0,
    this.cashReceived,
  });

  /// Equal for two tries at the same basket for the same customer. How it is
  /// paid may change between them.
  String get basket => <Object?>[
        for (final i in items) ...<Object?>[i.productId, i.description, i.quantity, i.unitPrice],
        customerId,
      ].join('|');
}

class PosReturnParams {
  final String orderId;
  final List<({String orderItemId, int quantity})> lines;
  final String method;
  final String? reason;

  const PosReturnParams({
    required this.orderId,
    required this.lines,
    required this.method,
    this.reason,
  });
}

class PosExchangeParams {
  final String returnOrderId;
  final List<({String orderItemId, int quantity})> lines;
  final String newOrderId;
  final String method;
  final String? reason;

  const PosExchangeParams({
    required this.returnOrderId,
    required this.lines,
    required this.newOrderId,
    required this.method,
    this.reason,
  });
}

abstract interface class PosRepository {
  /// GET /commerce/pos/shift
  Future<Either<Failure, PosShift?>> getCurrentShift();

  /// POST /commerce/pos/shift/open — OpenShiftDto: {openingCash}
  Future<Either<Failure, PosShift>> openShift(double openingCash);

  /// POST /commerce/pos/shift/close — CloseShiftDto: {countedCash, notes?}
  Future<Either<Failure, PosShift>> closeShift(double countedCash, {String? notes});

  /// Step 1 of a POS sale: POST /commerce/orders with channel=pos.
  /// Returns the order id. The same [clientKey] gives the same order, so it may
  /// be asked again after a dropped line.
  Future<Either<Failure, String>> createPosOrder(PosSaleParams params, {required String clientKey});

  /// Step 2 of a POS sale: POST /commerce/orders/{orderId}/checkout.
  /// If the backend returns HTTP 409 (order_already_invoiced), treats it as
  /// success and loads the receipt for that order — safe because the checkout
  /// function uses an advisory lock and refuses a repeat.
  Future<Either<Failure, PosSale>> checkoutPosOrder(
    String orderId,
    PosSaleParams params,
  );

  /// GET /commerce/pos/returns/lookup?code=...
  Future<Either<Failure, ReturnLookup?>> lookupReturn(String code);

  /// POST /commerce/pos/returns — PosReturnDto
  Future<Either<Failure, PosReturn>> recordReturn(PosReturnParams params);

  /// POST /commerce/pos/exchange — PosExchangeDto
  Future<Either<Failure, PosExchange>> recordExchange(PosExchangeParams params);

  /// GET /commerce/orders/{id}/receipt
  Future<Either<Failure, SaleReceipt>> getReceipt(String orderId);

  /// Counter sales since [from], with who sold and how they were paid.
  Future<Either<Failure, CashierReview>> getReview(DateTime from);
}
