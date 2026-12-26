import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/pos_sale.dart';
import '../../domain/entities/cashier_review.dart';
import '../../domain/entities/pos_shift.dart';
import '../../domain/entities/sale_receipt.dart';
import '../../domain/repositories/pos_repository.dart';
import '../datasources/pos_remote_data_source.dart';
import '../models/pos_sale_model.dart';
import '../models/sale_receipt_model.dart';

class PosRepositoryImpl implements PosRepository {
  const PosRepositoryImpl(this._remote);
  final PosRemoteDataSource _remote;

  @override
  Future<Either<Failure, PosShift?>> getCurrentShift() async {
    try {
      return right(await _remote.getCurrentShift());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, PosShift>> openShift(double openingCash) async {
    try {
      return right(await _remote.openShift(openingCash));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, PosShift>> closeShift(double countedCash,
      {String? notes}) async {
    try {
      return right(await _remote.closeShift(countedCash, notes: notes));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> createPosOrder(PosSaleParams params) async {
    try {
      return right(await _remote.createPosOrder(params));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  /// Checkout for the given orderId.
  ///
  /// HTTP 409 is only treated as "already invoiced / success" when the backend
  /// code is explicitly `order_already_invoiced`. Other 409 codes
  /// (stock_insufficient, batch_insufficient, batch_expired, shift_not_open,
  /// etc.) mean the sale was REFUSED and must surface as a clear error.
  ///
  /// If code is null/absent on a 409 (unexpected gateway behaviour), we still
  /// try to load the receipt. We only accept it as success when the receipt
  /// contains an invoice number — proving an invoice actually exists.
  @override
  Future<Either<Failure, PosSale>> checkoutPosOrder(
    String orderId,
    PosSaleParams params,
  ) async {
    try {
      return right(await _remote.checkoutPosOrder(orderId, params));
    } on BackendApiException catch (e) {
      if (e.statusCode == 409) {
        final code = e.code;

        // Other well-known 409 refusal codes → clear error, NOT a silent success.
        const Set<String> refusalCodes = {
          'stock_insufficient',
          'batch_insufficient',
          'batch_expired',
          'shift_not_open',
        };
        if (code != null && refusalCodes.contains(code)) {
          return left(failureFromApi(e));
        }

        if (code == 'order_already_invoiced' || code == null) {
          // Load the receipt and verify an invoice actually exists.
          try {
            final receipt = await _remote.getReceipt(orderId);
            // Guard: only accept as success when there is a real invoice.
            // The receipt carries the invoice number, never its id.
            final String? invoice = receipt['invoiceNumber'] as String?;
            if (invoice == null || invoice.isEmpty) {
              // No invoice found — the 409 was not order_already_invoiced.
              return left(failureFromApi(e));
            }
            return right(_saleFromReceipt(orderId, receipt, params));
          } on BackendApiException catch (re) {
            return left(failureFromApi(re));
          } catch (re) {
            return left(UnknownFailure(debugMessage: re.toString()));
          }
        }

        // Unknown 409 code → surface as error.
        return left(failureFromApi(e));
      }
      return left(failureFromApi(e));
    } on FormatException catch (e) {
      return left(ServerFailure(
          debugMessage: e.toString(),
          userMessage: 'Unexpected response from server.'));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  /// Builds a minimal PosSale from the receipt map (GET /orders/{id}/receipt).
  /// pos_receipt returns: {orderNumber, currency, total (required), ...}.
  PosSale _saleFromReceipt(
      String orderId, Map<String, dynamic> r, PosSaleParams params) {
    final rawTotal = r['total'];
    if (rawTotal == null) {
      throw const FormatException('pos_receipt missing total');
    }
    final totalDouble = (rawTotal as num).toDouble();
    final receipt = CheckoutReceiptModel(
      invoiceId: orderId, // best effort — receipt doesn't return invoiceId directly
      orderNumber: r['orderNumber'] as String? ?? '',
      total: totalDouble,
      currency: r['currency'] as String? ?? 'EGP',
      paid: true, // already invoiced
      method: params.paymentMethod,
    );
    final rawItems = r['items'] as List<dynamic>? ?? [];
    return PosSaleModel(
      id: orderId,
      items: rawItems
          .map((e) => _receiptItemToSaleItem(e as Map<String, dynamic>))
          .toList(),
      total: totalDouble,
      currency: r['currency'] as String? ?? 'EGP',
      receipt: receipt,
      createdAt: r['issuedAt'] != null
          ? DateTime.parse(r['issuedAt'] as String)
          : DateTime.now(),
    );
  }

  PosSaleItem _receiptItemToSaleItem(Map<String, dynamic> e) {
    final rawUnit = e['unitPrice'];
    final rawLine = e['lineTotal'];
    if (rawUnit == null) throw const FormatException('receipt item missing unitPrice');
    if (rawLine == null) throw const FormatException('receipt item missing lineTotal');
    return PosSaleItem(
      description: e['description'] as String,
      quantity: (e['quantity'] as num).toInt(),
      unitPrice: (rawUnit as num).toDouble(),
      lineTotal: (rawLine as num).toDouble(),

    );
  }

  @override
  Future<Either<Failure, ReturnLookup?>> lookupReturn(String code) async {
    try {
      return right(await _remote.lookupReturn(code));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, PosReturn>> recordReturn(
      PosReturnParams params) async {
    try {
      return right(await _remote.recordReturn(params));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } on FormatException catch (e) {
      return left(ServerFailure(
          debugMessage: e.toString(),
          userMessage: 'Unexpected response from server.'));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, PosExchange>> recordExchange(
      PosExchangeParams params) async {
    try {
      return right(await _remote.recordExchange(params));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } on FormatException catch (e) {
      return left(ServerFailure(
          debugMessage: e.toString(),
          userMessage: 'Unexpected response from server.'));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, SaleReceipt>> getReceipt(String orderId) async {
    try {
      return right(saleReceiptFromJson(await _remote.getReceipt(orderId)));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CashierReview>> getReview(DateTime from) async {
    try {
      return right(await _remote.getReview(from));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
