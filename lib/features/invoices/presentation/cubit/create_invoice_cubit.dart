import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../customers/domain/entities/customer.dart';
import '../../domain/entities/invoice_line_item.dart';
import '../../domain/entities/invoice_list_item.dart';
import '../../domain/usecases/create_invoice.dart';
import 'create_invoice_state.dart';

class CreateInvoiceCubit extends Cubit<CreateInvoiceState> {
  final CreateInvoice _createInvoice;
  InvoiceListItem? _createdInvoice;

  CreateInvoiceCubit(this._createInvoice) : super(const CreateInvoiceState());

  InvoiceListItem? get createdInvoice => _createdInvoice;

  void setCustomer(Customer customer) => emit(state.copyWith(customer: customer));
  void setCurrency(String code) => emit(state.copyWith(currencyCode: code));
  void addItem(InvoiceLineItem item) =>
      emit(state.copyWith(items: [...state.items, item]));
  void removeItemAt(int index) {
    final next = List<InvoiceLineItem>.from(state.items)..removeAt(index);
    emit(state.copyWith(items: next));
  }
  void setDiscount(double discount) => emit(state.copyWith(discount: discount));
  void toggleVat(bool value) => emit(state.copyWith(applyVat: value));
  void setNotes(String? notes) => emit(state.copyWith(notes: notes));
  void setDueAt(DateTime? date) => emit(state.copyWith(dueAt: date));

  Future<void> submit() async {
    if (!state.canSubmit) return;
    emit(state.copyWith(submission: const FormSubmitting()));
    final result = await _createInvoice(CreateInvoiceParams(
      customerId: state.customer?.id,
      currencyCode: state.currencyCode,
      discount: state.discount,
      vatRate: state.applyVat ? 14.0 : 0.0,
      items: state.items,
      notes: state.notes,
      dueAt: state.dueAt,
    ));
    result.fold(
      (Failure f) => emit(state.copyWith(
        submission: FormFailure(mapFailureToMessage(f, fallback: 'Could not create invoice.')),
      )),
      (InvoiceListItem inv) {
        _createdInvoice = inv;
        emit(state.copyWith(submission: const FormSuccess()));
      },
    );
  }
}
