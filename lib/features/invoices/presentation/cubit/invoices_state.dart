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

class InvoicesError extends InvoicesState {
  final String message;
  const InvoicesError(this.message);
}
