import 'package:fpdart/fpdart.dart' show Either, Unit;

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/flow_run.dart';
import '../../domain/entities/workflow.dart';
import '../../domain/usecases/workflow_usecases.dart';

typedef WorkflowsData = ({MyWorkflows mine, String? businessType});

class WorkflowsCubit extends LoadCubit<WorkflowsData> {
  WorkflowsCubit(super.access, this._get, this._change, this._stop);
  final GetWorkflows _get;
  final ChangeWorkflow _change;
  final StopWorkflows _stop;

  @override
  Future<Either<Failure, WorkflowsData>> fetch(WorkspaceAccess? access) async =>
      (await _get(const NoParams())).map((MyWorkflows m) => (mine: m, businessType: access?.businessType));

  /// Null when it is saved; otherwise why not.
  Future<Failure?> change(Workflow workflow, FlowSettings settings) => _then(_change(workflow, settings));
  Future<Failure?> stopAll({required bool stop}) => _then(_stop(stop: stop));

  /// The list is read again also when the answer was lost: it may be saved.
  Future<Failure?> _then(Future<Either<Failure, Unit>> work) async {
    final Failure? failure = (await work).getLeft().toNullable();
    if (!isClosed && (failure == null || failure is NetworkFailure)) await load(quiet: true);
    return failure;
  }
}

typedef RunsData = ({List<FlowRun> runs, int total, bool loadingMore});

/// What the workflows did, newest first.
class FlowRunsCubit extends LoadCubit<RunsData> {
  FlowRunsCubit(super.access, this._get);
  final GetFlowRuns _get;

  RunStatus? _status;
  RunStatus? get status => _status;

  @override
  Future<Either<Failure, RunsData>> fetch(WorkspaceAccess? access) async =>
      (await _get(status: _status)).map((RunList r) => (runs: r.runs, total: r.total, loadingMore: false));

  Future<void> show(RunStatus? status) {
    _status = status;
    return load();
  }

  Future<Failure?> more() async {
    final LoadState<RunsData> before = state;
    if (before is! LoadDone<RunsData> || before.data.loadingMore) return null;
    final RunsData d = before.data;
    final LoadDone<RunsData> busy = LoadDone<RunsData>((runs: d.runs, total: d.total, loadingMore: true));
    emit(busy);
    final Either<Failure, RunList> r = await _get(status: _status, offset: d.runs.length);
    // Another filter or a reload came in between.
    if (isClosed || state != busy) return null;
    return r.fold((Failure f) {
      emit(before);
      return f;
    }, (RunList next) {
      final Set<String> known = <String>{for (final FlowRun x in d.runs) x.id};
      final List<FlowRun> fresh = next.runs.where((FlowRun x) => !known.contains(x.id)).toList();
      emit(LoadDone<RunsData>((
        runs: <FlowRun>[...d.runs, ...fresh],
        total: fresh.isEmpty ? d.runs.length : next.total,
        loadingMore: false,
      )));
      return null;
    });
  }
}

class FlowRunCubit extends LoadCubit<FlowRun> {
  FlowRunCubit(super.access, this._get, this.id);
  final GetFlowRun _get;
  final String id;

  @override
  Future<Either<Failure, FlowRun>> fetch(WorkspaceAccess? access) => _get(id);
}
