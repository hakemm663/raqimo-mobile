import '../../../../core/error/failures.dart';
import '../../domain/entities/pos_sale.dart';
import '../../domain/entities/sale_receipt.dart';
import '../../domain/repositories/pos_repository.dart';

sealed class PosSaleState {
  const PosSaleState();
}

class PosSaleIdle extends PosSaleState {
  const PosSaleIdle();
}

class PosSaleSending extends PosSaleState {
  const PosSaleSending();
}

/// The connection dropped while the order was being made: it may or may not
/// exist. Never sent again by itself.
class PosSaleOrderUnknown extends PosSaleState {
  const PosSaleOrderUnknown();
}

/// The connection dropped after the order was made. Asking again for the same
/// order is safe: the server never bills one twice.
class PosSalePaymentUnconfirmed extends PosSaleState {
  const PosSalePaymentUnconfirmed(this.orderId, this.originalParams);
  final String orderId;
  final PosSaleParams originalParams;
}

class PosSaleSuccess extends PosSaleState {
  const PosSaleSuccess({required this.orderId, required this.params, this.receipt, this.exchange});
  final String orderId;
  final PosSaleParams params;

  /// Null when the sale went through but the receipt could not be read.
  final SaleReceipt? receipt;
  final PosExchange? exchange;
}

class PosSaleError extends PosSaleState {
  const PosSaleError(this.failure);
  final Failure failure;
}
