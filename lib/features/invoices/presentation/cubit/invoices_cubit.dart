import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/error_messages.dart';
import '../../domain/entities/invoice_list_item.dart';
import '../../domain/usecases/get_invoices.dart';
import 'invoices_state.dart';

class InvoicesCubit extends Cubit<InvoicesState> {
  /// [saved] reads the copy on the device, shown while the server answers.
  InvoicesCubit(this._getInvoices, {GetInvoices? saved})
      : _saved = saved,
        super(const InvoicesLoading());
  final GetInvoices? _saved;
  final GetInvoices _getInvoices;

  Future<void> load({String? status}) async {
    final GetInvoicesParams params = GetInvoicesParams(status: status);
    if (state is! InvoicesLoaded) {
      final List<InvoiceListItem>? saved = (await _saved?.call(params))?.toNullable();
      if (isClosed) return;
      emit(saved == null || saved.isEmpty ? const InvoicesLoading() : InvoicesLoaded(saved));
    }
    await _ask(params);
  }

  /// Same question again without a spinner, for live updates.
  Future<void> refresh() => _ask(const GetInvoicesParams());

  Future<void> _ask(GetInvoicesParams params) async {
    final result = await _getInvoices(params);
    if (isClosed) return;
    result.fold(
      (f) {
        // The list on screen is older, not wrong: keep it.
        if (state is InvoicesLoaded) return;
        if (f is NetworkFailure) {
          emit(const InvoicesOffline());
        } else {
          emit(InvoicesError(mapFailureToMessage(f, fallback: 'Could not load invoices.')));
        }
      },
      (invoices) {
        if (invoices.isEmpty) {
          emit(const InvoicesEmpty());
        } else {
          emit(InvoicesLoaded(invoices));
        }
      },
    );
  }
}
