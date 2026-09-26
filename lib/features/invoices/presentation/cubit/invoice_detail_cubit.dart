import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../payments/domain/usecases/record_payment.dart';
import '../../domain/usecases/get_invoice.dart';
import '../../domain/usecases/share_invoice.dart';
import '../../domain/usecases/update_invoice_status.dart';
import '../../domain/usecases/void_invoice.dart';
import 'invoice_detail_state.dart';

class InvoiceDetailCubit extends Cubit<InvoiceDetailState> {
  InvoiceDetailCubit(
    this._getInvoice,
    this._voidInvoice,
    this._shareInvoice,
    this._recordPayment,
    this._updateStatus,
  ) : super(const InvoiceDetailLoading());

  final GetInvoice _getInvoice;
  final VoidInvoice _voidInvoice;
  final ShareInvoice _shareInvoice;
  final RecordPayment _recordPayment;
  final UpdateInvoiceStatus _updateStatus;

  Future<void> load(String id) async {
    emit(const InvoiceDetailLoading());
    final result = await _getInvoice(id);
    result.fold(
      (f) => emit(InvoiceDetailError(
          mapFailureToMessage(f, fallback: 'Could not load invoice.'))),
      (invoice) => emit(InvoiceDetailLoaded(invoice)),
    );
  }

  /// Voids the invoice and reloads. Returns null on success, or a user-facing
  /// error message on failure.
  Future<String?> voidInvoice(String id) async {
    final current = state;
    if (current is! InvoiceDetailLoaded) return null;
    final result = await _voidInvoice(id);
    return result.fold(
      (f) => mapFailureToMessage(f, fallback: 'Could not void the invoice.'),
      (_) {
        unawaited(load(id));
        return null;
      },
    );
  }

  /// Records a manual payment against the invoice, then reloads it so the
  /// totals (paid / outstanding / status) reflect the new payment. Returns
  /// null on success, or a user-facing error message on failure.
  Future<String?> recordPayment({
    required String invoiceId,
    required double amount,
    required String currency,
    String? method,
    String? reference,
    DateTime? paidAt,
  }) async {
    final result = await _recordPayment(RecordPaymentParams(
      invoiceId: invoiceId,
      amount: amount,
      currency: currency,
      method: method,
      reference: reference,
      paidAt: paidAt,
    ));
    return result.fold(
      (f) => mapFailureToMessage(f, fallback: 'Could not record the payment.'),
      (_) {
        unawaited(load(invoiceId));
        return null;
      },
    );
  }

  /// Transitions the invoice to [status] and reloads. Returns null on
  /// success or a user-facing error message.
  Future<String?> updateStatus(String id, String status) async {
    final result =
        await _updateStatus(UpdateInvoiceStatusParams(id: id, status: status));
    return result.fold(
      (f) => mapFailureToMessage(f, fallback: 'Could not update status.'),
      (_) {
        unawaited(load(id));
        return null;
      },
    );
  }

  /// Returns `(url, null)` on success or `(null, message)` on failure so the
  /// page can show the real reason (offline, expired session, …) instead of a
  /// generic string — consistent with [updateStatus] and the other actions.
  Future<(String? url, String? error)> share(String id) async {
    final current = state;
    if (current is! InvoiceDetailLoaded) return (null, null);
    emit(current.copyWith(shareLoading: true));
    final result = await _shareInvoice(id);
    return result.fold(
      (f) {
        emit(current.copyWith(shareLoading: false));
        return (
          null,
          mapFailureToMessage(f,
              fallback: 'Could not create a share link. Please try again.'),
        );
      },
      (url) {
        emit(current.copyWith(shareUrl: url, shareLoading: false));
        return (url, null);
      },
    );
  }
}
