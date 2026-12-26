import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/decisions_report.dart';
import '../../domain/usecases/get_decisions.dart';

/// State for the "What to do next" decisions report. loading / loaded / empty
/// (loaded but nothing to act on) / offline / error are all distinct so each
/// screen state offers its own next step (spec §3).
sealed class DecisionsState {
  const DecisionsState();
}

class DecisionsLoading extends DecisionsState {
  const DecisionsLoading();
}

class DecisionsLoaded extends DecisionsState {
  const DecisionsLoaded(this.report);
  final DecisionsReport report;
}

/// Loaded, but nothing needs a decision this period (not a failure).
class DecisionsEmpty extends DecisionsState {
  const DecisionsEmpty(this.report);

  /// Products and the 90-day view are still available even with no decisions.
  final DecisionsReport report;
}

class DecisionsOffline extends DecisionsState {
  const DecisionsOffline();
}

class DecisionsError extends DecisionsState {
  const DecisionsError(this.message);
  final String message;
}

class DecisionsCubit extends Cubit<DecisionsState> {
  DecisionsCubit(this._getDecisions) : super(const DecisionsLoading());

  final GetDecisions _getDecisions;
  String _period = 'month';

  String get period => _period;

  Future<void> load({String? period}) async {
    if (period != null) _period = period;
    if (state is! DecisionsLoaded) emit(const DecisionsLoading());
    final result = await _getDecisions(_period);
    if (isClosed) return;
    result.fold(
      (Failure f) => emit(switch (f) {
        NetworkFailure() => const DecisionsOffline(),
        _ => DecisionsError(mapFailureToMessage(f, fallback: 'Could not load your next steps.')),
      }),
      (DecisionsReport r) =>
          emit(r.hasDecisions ? DecisionsLoaded(r) : DecisionsEmpty(r)),
    );
  }

  Future<void> refresh() => load();
}
