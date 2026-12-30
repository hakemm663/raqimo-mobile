import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/flow_run.dart';
import '../entities/workflow.dart';
import '../repositories/workflow_repository.dart';

class GetWorkflows implements UseCase<MyWorkflows, NoParams> {
  const GetWorkflows(this._repo);
  final WorkflowRepository _repo;

  @override
  Future<Either<Failure, MyWorkflows>> call(NoParams params) => _repo.all();
}

class ChangeWorkflow {
  const ChangeWorkflow(this._repo);
  final WorkflowRepository _repo;

  /// A limit only counts while the workflow runs alone; otherwise it goes back
  /// to 0, so switching it on later never uses a forgotten one.
  Future<Either<Failure, Unit>> call(Workflow workflow, FlowSettings s) => _repo.save(workflow.key, (
        mode: s.mode,
        autoUpTo: !workflow.limited
            ? null
            : s.mode == FlowMode.auto
                ? s.autoUpTo ?? 0
                : 0,
        holdMinutes: workflow.isSale ? s.holdMinutes : null,
        sellFromStock: workflow.isSale ? s.sellFromStock : null,
      ));
}

class StopWorkflows {
  const StopWorkflows(this._repo);
  final WorkflowRepository _repo;

  Future<Either<Failure, Unit>> call({required bool stop}) => _repo.stopAll(stop: stop);
}

class GetFlowRuns {
  const GetFlowRuns(this._repo);
  final WorkflowRepository _repo;

  Future<Either<Failure, RunList>> call({RunStatus? status, int offset = 0}) =>
      _repo.runs(status: status, offset: offset);
}

class GetFlowRun implements UseCase<FlowRun, String> {
  const GetFlowRun(this._repo);
  final WorkflowRepository _repo;

  @override
  Future<Either<Failure, FlowRun>> call(String id) => _repo.run(id);
}
