import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/project_entities.dart';
import '../../domain/usecases/project_usecases.dart';

// ---------------------------------------------------------------------------
// Shared sealed state (same shape as OsState in workspace feature)
// ---------------------------------------------------------------------------

sealed class ProjectState<T> {
  const ProjectState();
}

final class ProjectLoading<T> extends ProjectState<T> {
  const ProjectLoading();
}

final class ProjectLoaded<T> extends ProjectState<T> {
  const ProjectLoaded(this.data, {this.busy = false, this.actionError});
  final T data;
  final bool busy;
  final Failure? actionError;
}

final class ProjectFailed<T> extends ProjectState<T> {
  const ProjectFailed(this.failure);
  final Failure failure;
}

// ---------------------------------------------------------------------------
// Projects list cubit
// ---------------------------------------------------------------------------

class ProjectsCubit extends Cubit<ProjectState<List<WorkProject>>> {
  ProjectsCubit(this._get) : super(const ProjectLoading());
  final GetProjects _get;
  String? _statusFilter;

  Future<void> load({bool quiet = false, String? status}) async {
    if (status != null) _statusFilter = status;
    if (!quiet || state is! ProjectLoaded) emit(const ProjectLoading());
    final Either<Failure, List<WorkProject>> r = await _get(_statusFilter);
    if (isClosed) return;
    emit(r.fold(ProjectFailed.new, ProjectLoaded.new));
  }

  void filter(String? status) => load(status: status);
}

// ---------------------------------------------------------------------------
// Project detail cubit
// ---------------------------------------------------------------------------

class ProjectDetailCubit extends Cubit<ProjectState<WorkProjectDetail>> {
  ProjectDetailCubit(this._get) : super(const ProjectLoading());
  final GetProjectDetail _get;

  Future<void> load(String id) async {
    emit(const ProjectLoading());
    final Either<Failure, WorkProjectDetail> r = await _get(id);
    if (isClosed) return;
    emit(r.fold(ProjectFailed.new, ProjectLoaded.new));
  }
}

// ---------------------------------------------------------------------------
// Work calendar cubit
// ---------------------------------------------------------------------------

class CalendarCubit extends Cubit<ProjectState<List<CalendarEntry>>> {
  CalendarCubit(this._get) : super(const ProjectLoading());
  final GetWorkCalendar _get;

  /// Loads the month that contains [anchor] (defaults to now).
  Future<void> loadMonth({DateTime? anchor, bool mine = false}) async {
    final DateTime ref = anchor ?? DateTime.now();
    final DateTime from = DateTime(ref.year, ref.month);
    final DateTime to = DateTime(ref.year, ref.month + 1, 0); // last day
    emit(const ProjectLoading());
    final Either<Failure, List<CalendarEntry>> r =
        await _get((from: from, to: to, mine: mine));
    if (isClosed) return;
    emit(r.fold(ProjectFailed.new, ProjectLoaded.new));
  }

  Future<void> loadRange({
    required DateTime from,
    required DateTime to,
    bool mine = false,
  }) async {
    final ProjectState<List<CalendarEntry>> current = state;
    if (current is ProjectLoaded<List<CalendarEntry>>) {
      emit(ProjectLoaded(current.data, busy: true));
    } else {
      emit(const ProjectLoading());
    }
    final Either<Failure, List<CalendarEntry>> r =
        await _get((from: from, to: to, mine: mine));
    if (isClosed) return;
    emit(r.fold(ProjectFailed.new, ProjectLoaded.new));
  }
}
