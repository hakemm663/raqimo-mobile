import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/error_messages.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../../payments/domain/usecases/delete_payment.dart';
import '../../../payments/domain/usecases/get_payments.dart';
import '../../../payments/domain/usecases/record_payment.dart';
import '../../domain/entities/invoice_event.dart';
import '../../domain/usecases/get_invoice.dart';
import '../../domain/usecases/invoice_actions.dart';
// RemindInvoice is defined in invoice_actions.dart
import '../../domain/usecases/share_invoice.dart';
import '../../domain/usecases/void_invoice.dart';
import 'invoice_detail_state.dart';

/// One invoice: its lines and totals, the payments against it, and the
/// tracking timeline. Every action goes to the backend and then reloads, so
/// the screen always shows the server's truth (status, paid, balance).
class InvoiceDetailCubit extends Cubit<InvoiceDetailState> {
  InvoiceDetailCubit(
    this._getInvoice,
    this._voidInvoice,
    this._shareInvoice,
    this._recordPayment,
    this._sendInvoice,
    this._getPayments,
    this._deletePayment,
    this._getTimeline,
    this._downloadPdf,
    this._recordShared, [
    this._remindInvoice,
  ]) : super(const InvoiceDetailLoading());

  final GetInvoice _getInvoice;
  final VoidInvoice _voidInvoice;
  final ShareInvoice _shareInvoice;
  final RecordPayment _recordPayment;
  final SendInvoice _sendInvoice;
  final GetPayments _getPayments;
  final DeletePayment _deletePayment;
  final GetInvoiceTimeline _getTimeline;
  final DownloadInvoicePdf _downloadPdf;
  final RecordInvoiceShared _recordShared;
  final RemindInvoice? _remindInvoice;

  String _id = '';
  String get invoiceId => _id;

  /// True while any mutating action is executing — prevents double-submit.
  bool get _isActing => state is InvoiceDetailActing;

  /// Loads the invoice, then its payments and timeline. The invoice decides
  /// success; payments/timeline failing just leaves those sections empty.
  Future<void> load(String id, {bool quiet = false}) async {
    _id = id;
    if (!quiet || state is! InvoiceDetailLoaded) emit(const InvoiceDetailLoading());
    // Started together, awaited in turn — the three calls run in parallel.
    final invoiceF = _getInvoice(id);
    final paymentsF = _getPayments(GetPaymentsParams(invoiceId: id));
    final eventsF = _getTimeline(id);
    final invoiceResult = await invoiceF;
    final List<Payment> payments = (await paymentsF).getOrElse((_) => const <Payment>[]);
    final List<InvoiceEvent> events = (await eventsF).getOrElse((_) => const <InvoiceEvent>[]);
    if (isClosed) return;
    final String? previousUrl = switch (state) {
      InvoiceDetailLoaded(:final shareUrl) => shareUrl,
      _ => null,
    };
    invoiceResult.fold(
      (f) {
        if (f is NetworkFailure) {
          emit(const InvoiceDetailOffline());
        } else {
          emit(InvoiceDetailError(mapFailureToMessage(f, fallback: 'Could not load invoice.')));
        }
      },
      (invoice) => emit(InvoiceDetailLoaded(invoice, payments: payments, events: events, shareUrl: previousUrl)),
    );
  }

  Future<void> retry() => load(_id);

  /// Voids the invoice. Returns null on success, or a user-facing message.
  Future<String?> voidInvoice() async {
    if (_isActing) return null;
    final current = state;
    if (current is! InvoiceDetailLoaded) return null;
    emit(InvoiceDetailActing(current));
    final result = await _voidInvoice(_id);
    if (isClosed) return null;
    return result.fold(
      (f) {
        emit(current);
        return mapFailureToMessage(f, fallback: 'Could not void the invoice.');
      },
      (_) {
        unawaited(load(_id, quiet: true));
        return null;
      },
    );
  }

  /// Draft → sent. Returns null on success, or a user-facing message.
  Future<String?> send() async {
    if (_isActing) return null;
    final current = state;
    if (current is! InvoiceDetailLoaded) return null;
    emit(InvoiceDetailActing(current));
    final result = await _sendInvoice(_id);
    if (isClosed) return null;
    return result.fold(
      (f) {
        emit(current);
        return mapFailureToMessage(f, fallback: 'Could not send the invoice.');
      },
      (String? url) {
        if (url != null) {
          emit(current.copyWith(shareUrl: url));
        }
        unawaited(load(_id, quiet: true));
        return null;
      },
    );
  }

  /// Sends a payment reminder to the customer via [channel].
  /// [channel] must match RemindInvoiceDto values (currently only "whatsapp").
  /// Returns null on success, or a user-facing message on failure.
  Future<String?> remind({required String channel}) async {
    if (_remindInvoice == null) return 'Remind is not available yet.';
    if (_isActing) return null;
    final current = state;
    if (current is! InvoiceDetailLoaded) return null;
    emit(InvoiceDetailActing(current));
    final result = await _remindInvoice(RemindInvoiceParams(id: _id, channel: channel));
    if (isClosed) return null;
    return result.fold(
      (f) {
        emit(current);
        return mapFailureToMessage(f, fallback: 'Could not send the reminder.');
      },
      (_) {
        emit(current);
        return null;
      },
    );
  }

  /// Records money received against this invoice, then reloads totals.
  Future<String?> recordPayment({
    required double amount,
    required String currency,
    String? method,
    String? reference,
    DateTime? paidAt,
  }) async {
    if (_isActing) return null;
    final current = state;
    if (current is! InvoiceDetailLoaded) return null;
    emit(InvoiceDetailActing(current));
    final result = await _recordPayment(RecordPaymentParams(
      invoiceId: _id,
      amount: amount,
      currency: currency,
      method: method,
      reference: reference,
      paidAt: paidAt,
    ));
    if (isClosed) return null;
    return result.fold(
      (f) {
        emit(current);
        return mapFailureToMessage(f, fallback: 'Could not record the payment.');
      },
      (_) {
        unawaited(load(_id, quiet: true));
        return null;
      },
    );
  }

  Future<String?> deletePayment(String paymentId) async {
    if (_isActing) return null;
    final current = state;
    if (current is! InvoiceDetailLoaded) return null;
    emit(InvoiceDetailActing(current));
    final result = await _deletePayment(paymentId);
    if (isClosed) return null;
    return result.fold(
      (f) {
        emit(current);
        return mapFailureToMessage(f, fallback: 'Could not remove the payment.');
      },
      (_) {
        unawaited(load(_id, quiet: true));
        return null;
      },
    );
  }

  /// Returns `(url, null)` on success or `(null, message)` on failure.
  Future<(String? url, String? error)> share() async {
    if (_isActing) return (null, null);
    final current = state;
    if (current is! InvoiceDetailLoaded) return (null, null);
    emit(current.copyWith(shareLoading: true));
    final result = await _shareInvoice(_id);
    if (isClosed) return (null, null);
    return result.fold(
      (f) {
        emit(current.copyWith(shareLoading: false));
        return (null, mapFailureToMessage(f, fallback: 'Could not create a share link. Please try again.'));
      },
      (url) {
        emit(current.copyWith(shareUrl: url, shareLoading: false));
        return (url, null);
      },
    );
  }

  /// Adds a "delivered" step to the timeline after the owner shares the link.
  Future<void> markShared(String channel) async {
    await _recordShared(RecordInvoiceSharedParams(id: _id, channel: channel));
    if (!isClosed) unawaited(load(_id, quiet: true));
  }

  /// The official PDF bytes, or a user-facing message.
  Future<(List<int>? bytes, String? error)> pdf() async {
    final current = state;
    if (current is! InvoiceDetailLoaded) return (null, null);
    emit(current.copyWith(pdfLoading: true));
    final result = await _downloadPdf(_id);
    if (!isClosed && state is InvoiceDetailLoaded) {
      emit((state as InvoiceDetailLoaded).copyWith(pdfLoading: false));
    }
    return result.fold(
      (f) => (null, mapFailureToMessage(f, fallback: "The PDF couldn't be created. Please try again.")),
      (bytes) => (bytes, null),
    );
  }
}
