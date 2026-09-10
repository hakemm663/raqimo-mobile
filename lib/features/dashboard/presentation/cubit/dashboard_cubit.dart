import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../domain/usecases/get_dashboard_summary.dart';
import 'dashboard_state.dart';

/// Depends only on [GetDashboardSummary] — never on the repository or
/// Supabase client directly (see .claude/skills/flutter-cubit).
class DashboardCubit extends Cubit<DashboardState> {
  final GetDashboardSummary _getDashboardSummary;

  DashboardCubit(this._getDashboardSummary) : super(const DashboardInitial());

  Future<void> loadCurrentMonth() async {
    final DateTime now = DateTime.now();
    final DateTime periodStart = DateTime(now.year, now.month);
    final DateTime periodEnd = DateTime(now.year, now.month + 1)
        .subtract(const Duration(seconds: 1));

    emit(const DashboardLoading());
    final result = await _getDashboardSummary(
      GetDashboardSummaryParams(periodStart: periodStart, periodEnd: periodEnd),
    );
    result.fold(
      (Failure failure) => emit(
        DashboardError(
          mapFailureToMessage(
            failure,
            fallback: 'Could not load your dashboard. Please try again.',
          ),
        ),
      ),
      (data) => emit(DashboardLoaded(data)),
    );
  }
}
