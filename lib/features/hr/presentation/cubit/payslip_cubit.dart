import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/payslip.dart';
import '../../domain/usecases/payslip_usecases.dart';

// ---------------------------------------------------------------------------
// Sealed state
// ---------------------------------------------------------------------------

sealed class PayslipState {
  const PayslipState();
}

final class PayslipLoading extends PayslipState {
  const PayslipLoading();
}

final class PayslipLoaded extends PayslipState {
  const PayslipLoaded(this.payslips, {this.busy = false, this.actionError});
  final List<Payslip> payslips;
  final bool busy;
  final Failure? actionError;
}

final class PayslipEmpty extends PayslipState {
  const PayslipEmpty();
}

final class PayslipFailed extends PayslipState {
  const PayslipFailed(this.failure);
  final Failure failure;
}

// ---------------------------------------------------------------------------
// Cubit — employee ID must come from workspace/hr (resolved before calling load)
// ---------------------------------------------------------------------------

class PayslipCubit extends Cubit<PayslipState> {
  PayslipCubit(this._get) : super(const PayslipLoading());
  final GetMyPayslips _get;

  /// [employeeId] is the authenticated employee's own ID, from /hr/employees/me.
  Future<void> load(String employeeId, {bool quiet = false}) async {
    if (!quiet || state is! PayslipLoaded) emit(const PayslipLoading());
    final Either<Failure, List<Payslip>> r = await _get(employeeId);
    if (isClosed) return;
    emit(r.fold(
      PayslipFailed.new,
      (list) => list.isEmpty ? const PayslipEmpty() : PayslipLoaded(list),
    ));
  }
}
