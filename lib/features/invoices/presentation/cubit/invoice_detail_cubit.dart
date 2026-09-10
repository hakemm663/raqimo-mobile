import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../domain/usecases/get_invoice.dart';
import '../../domain/usecases/share_invoice.dart';
import '../../domain/usecases/void_invoice.dart';
import 'invoice_detail_state.dart';

class InvoiceDetailCubit extends Cubit<InvoiceDetailState> {
  InvoiceDetailCubit(this._getInvoice, this._voidInvoice, this._shareInvoice)
      : super(const InvoiceDetailLoading());

  final GetInvoice _getInvoice;
  final VoidInvoice _voidInvoice;
  final ShareInvoice _shareInvoice;

  Future<void> load(String id) async {
    emit(const InvoiceDetailLoading());
    final result = await _getInvoice(id);
    result.fold(
      (f) => emit(InvoiceDetailError(
          mapFailureToMessage(f, fallback: 'Could not load invoice.'))),
      (invoice) => emit(InvoiceDetailLoaded(invoice)),
    );
  }

  Future<void> voidInvoice(String id) async {
    final current = state;
    if (current is! InvoiceDetailLoaded) return;
    final result = await _voidInvoice(id);
    result.fold(
      (f) => null,
      (_) => unawaited(load(id)),
    );
  }

  Future<String?> share(String id) async {
    final current = state;
    if (current is! InvoiceDetailLoaded) return null;
    emit(current.copyWith(shareLoading: true));
    final result = await _shareInvoice(id);
    return result.fold(
      (f) {
        emit(current.copyWith(shareLoading: false));
        return null;
      },
      (url) {
        emit(current.copyWith(shareUrl: url, shareLoading: false));
        return url;
      },
    );
  }
}
