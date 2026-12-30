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

/// The connection dropped: the sale may or may not have arrived. Asking again
/// is safe, the server makes and bills one order only once.
class PosSalePaymentUnconfirmed extends PosSaleState {
  const PosSalePaymentUnconfirmed(this.orderId, this.originalParams);

  /// Null when not even the order was answered.
  final String? orderId;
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
