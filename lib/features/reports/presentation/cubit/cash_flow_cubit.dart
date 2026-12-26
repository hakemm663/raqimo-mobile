import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/decisions_report.dart';
import '../../domain/usecases/get_cash_flow.dart';

/// State for the home money chart (cash flow). loading / loaded / empty /
/// offline / error are distinct (spec §3).
sealed class CashFlowState {
  const CashFlowState();
}

class CashFlowLoading extends CashFlowState {
  const CashFlowLoading();
}

class CashFlowLoaded extends CashFlowState {
  const CashFlowLoaded(this.points);
  final List<CashFlowPoint> points;
}

/// Loaded but no movements yet — a new business, not a failure.
class CashFlowEmpty extends CashFlowState {
  const CashFlowEmpty();
}

class CashFlowOffline extends CashFlowState {
  const CashFlowOffline();
}

class CashFlowError extends CashFlowState {
  const CashFlowError(this.message);
  final String message;
}

class CashFlowCubit extends Cubit<CashFlowState> {
  CashFlowCubit(this._getCashFlow) : super(const CashFlowLoading());

  final GetCashFlow _getCashFlow;

  Future<void> load({DateTime? from, DateTime? to}) async {
    if (state is! CashFlowLoaded) emit(const CashFlowLoading());
    final result = await _getCashFlow(CashFlowParams(from: from, to: to));
    if (isClosed) return;
    result.fold(
      (Failure f) => emit(switch (f) {
        NetworkFailure() => const CashFlowOffline(),
        _ => CashFlowError(mapFailureToMessage(f, fallback: 'Could not load cash flow.')),
      }),
      (List<CashFlowPoint> pts) =>
          emit(pts.isEmpty ? const CashFlowEmpty() : CashFlowLoaded(pts)),
    );
  }

  Future<void> refresh() => load();
}
