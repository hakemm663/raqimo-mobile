import '../../domain/entities/invoice_list_item.dart';

sealed class InvoicesState {
  const InvoicesState();
}

class InvoicesLoading extends InvoicesState {
  const InvoicesLoading();
}

class InvoicesLoaded extends InvoicesState {
  final List<InvoiceListItem> invoices;
  const InvoicesLoaded(this.invoices);
}

/// The list came back empty — no invoices for the current filter.
class InvoicesEmpty extends InvoicesState {
  const InvoicesEmpty();
}

/// No network connection; show cached data or prompt to retry.
class InvoicesOffline extends InvoicesState {
  const InvoicesOffline();
}

class InvoicesError extends InvoicesState {
  final String message;
  const InvoicesError(this.message);
}
