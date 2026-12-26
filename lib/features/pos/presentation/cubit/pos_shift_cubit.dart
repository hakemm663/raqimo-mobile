import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../domain/entities/pos_shift.dart';
import '../../domain/usecases/pos_usecases.dart';
import 'pos_shift_state.dart';

/// [open] and [close] answer with the failure, so the form that asked shows it
/// and keeps what was typed.
class PosShiftCubit extends Cubit<PosShiftState> {
  PosShiftCubit(this._getCurrentShift, this._openShift, this._closeShift) : super(const PosShiftLoading());

  final GetCurrentShift _getCurrentShift;
  final OpenShift _openShift;
  final CloseShift _closeShift;
  bool _sending = false;

  /// [quiet] keeps the till on screen: a failed refresh changes nothing.
  Future<void> load({bool quiet = false}) async {
    if (!quiet) emit(const PosShiftLoading());
    final Either<Failure, PosShift?> r = await _getCurrentShift();
    if (isClosed || _sending) return;
    r.fold(
      (Failure f) => quiet ? null : emit(PosShiftFailed(f)),
      (PosShift? s) => emit(s == null || !s.isOpen ? const PosShiftClosed() : PosShiftOpen(s)),
    );
  }

  Future<Failure?> openShift(double cash) => _send(() => _openShift(cash), PosShiftOpen.new);

  Future<Failure?> closeShift(double counted, {String? notes}) =>
      _send(() => _closeShift(counted, notes: notes), PosShiftClosed.new);

  Future<Failure?> _send(
      Future<Either<Failure, PosShift>> Function() call, PosShiftState Function(PosShift) next) async {
    if (_sending) return null;
    _sending = true;
    final Either<Failure, PosShift> r = await call();
    _sending = false;
    return r.fold((Failure f) => f, (PosShift s) {
      if (!isClosed) emit(next(s));
      return null;
    });
  }

  /// From the closed shift's summary to opening the next one.
  void startNew() => emit(const PosShiftClosed());
}
