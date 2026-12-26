import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../customers/domain/entities/customer.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_line_item.dart';
import '../../domain/usecases/create_invoice.dart';
import 'create_invoice_state.dart';

class CreateInvoiceCubit extends Cubit<CreateInvoiceState> {
  /// [currency] and [vatRate] are the active business's defaults.
  CreateInvoiceCubit(this._createInvoice, {String currency = 'EGP', double vatRate = 0, DateTime? today})
      : super(CreateInvoiceState(
          currencyCode: currency,
          vatRate: vatRate,
          applyVat: vatRate > 0,
          dueAt: dayAfter(today ?? DateTime.now(), defaultDueDays),
        ));

  final CreateInvoice _createInvoice;

  /// The calendar day [days] after [from]. Counts days, so a change of the clock
  /// in between cannot move it.
  static DateTime dayAfter(DateTime from, int days) => DateTime(from.year, from.month, from.day + days);

  void setCustomer(Customer customer) => emit(state.copyWith(customer: customer));
  void setCurrency(String code) => emit(state.copyWith(currencyCode: code));

  void addItem(InvoiceLineItem item) => emit(state.copyWith(items: <InvoiceLineItem>[...state.items, item]));

  /// Null takes the line off.
  void changeItem(int at, InvoiceLineItem? item) => emit(state.copyWith(items: <InvoiceLineItem>[
        ...state.items.take(at),
        if (item != null) item,
        ...state.items.skip(at + 1),
      ]));

  void setDiscount(double discount) => emit(state.copyWith(discount: discount));
  void toggleVat(bool value) => emit(state.copyWith(applyVat: value));
  void setNotes(String notes) => emit(state.copyWith(notes: notes));
  void setDueAt(DateTime date) => emit(state.copyWith(dueAt: date));

  Future<void> submit() async {
    if (!state.canSubmit) return;
    emit(state.copyWith(saving: true));
    final String notes = state.notes?.trim() ?? '';
    final Either<Failure, Invoice> result = await _createInvoice(CreateInvoiceParams(
      customerId: state.customer?.id,
      currency: state.currencyCode,
      discountAmount: state.discount,
      vatRate: state.applyVat ? state.vatRate : 0.0,
      items: state.items,
      notes: notes.isEmpty ? null : notes,
      dueDate: state.dueAt,
    ));
    if (isClosed) return;
    emit(result.fold(
      (Failure f) => state.copyWith(saving: false, failure: f),
      (Invoice invoice) => state.copyWith(saving: false, created: invoice),
    ));
  }
}
