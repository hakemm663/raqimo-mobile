import '../../domain/entities/invoice.dart';

sealed class InvoiceDetailState {
  const InvoiceDetailState();
}

class InvoiceDetailLoading extends InvoiceDetailState {
  const InvoiceDetailLoading();
}

class InvoiceDetailLoaded extends InvoiceDetailState {
  const InvoiceDetailLoaded(this.invoice, {this.shareUrl, this.shareLoading = false});
  final Invoice invoice;
  final String? shareUrl;
  final bool shareLoading;

  InvoiceDetailLoaded copyWith({
    Invoice? invoice,
    String? shareUrl,
    bool? shareLoading,
  }) =>
      InvoiceDetailLoaded(
        invoice ?? this.invoice,
        shareUrl: shareUrl ?? this.shareUrl,
        shareLoading: shareLoading ?? this.shareLoading,
      );
}

class InvoiceDetailError extends InvoiceDetailState {
  const InvoiceDetailError(this.message);
  final String message;
}
