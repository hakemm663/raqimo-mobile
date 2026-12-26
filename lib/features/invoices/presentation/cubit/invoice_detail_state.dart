import '../../../payments/domain/entities/payment.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_event.dart';

sealed class InvoiceDetailState {
  const InvoiceDetailState();
}

class InvoiceDetailLoading extends InvoiceDetailState {
  const InvoiceDetailLoading();
}

class InvoiceDetailLoaded extends InvoiceDetailState {
  const InvoiceDetailLoaded(
    this.invoice, {
    this.payments = const <Payment>[],
    this.events = const <InvoiceEvent>[],
    this.shareUrl,
    this.shareLoading = false,
    this.pdfLoading = false,
  });

  final Invoice invoice;
  final List<Payment> payments;

  /// Tracking timeline, newest first.
  final List<InvoiceEvent> events;
  final String? shareUrl;
  final bool shareLoading;
  final bool pdfLoading;

  InvoiceDetailLoaded copyWith({
    Invoice? invoice,
    List<Payment>? payments,
    List<InvoiceEvent>? events,
    String? shareUrl,
    bool? shareLoading,
    bool? pdfLoading,
  }) =>
      InvoiceDetailLoaded(
        invoice ?? this.invoice,
        payments: payments ?? this.payments,
        events: events ?? this.events,
        shareUrl: shareUrl ?? this.shareUrl,
        shareLoading: shareLoading ?? this.shareLoading,
        pdfLoading: pdfLoading ?? this.pdfLoading,
      );
}

class InvoiceDetailError extends InvoiceDetailState {
  const InvoiceDetailError(this.message);
  final String message;
}

/// Network was unavailable when trying to load the invoice.
class InvoiceDetailOffline extends InvoiceDetailState {
  const InvoiceDetailOffline();
}

/// An action (void, send, pay…) is in progress. Prevents double-submit.
class InvoiceDetailActing extends InvoiceDetailState {
  const InvoiceDetailActing(this.previous);
  final InvoiceDetailLoaded previous;
}
