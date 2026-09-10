import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../domain/usecases/get_invoices.dart';
import 'invoices_state.dart';

class InvoicesCubit extends Cubit<InvoicesState> {
  InvoicesCubit(this._getInvoices) : super(const InvoicesLoading());
  final GetInvoices _getInvoices;

  Future<void> load({String? status}) async {
    emit(const InvoicesLoading());
    final result = await _getInvoices(GetInvoicesParams(status: status));
    result.fold(
      (f) => emit(InvoicesError(mapFailureToMessage(f, fallback: 'Could not load invoices.'))),
      (invoices) => emit(InvoicesLoaded(invoices)),
    );
  }
}
