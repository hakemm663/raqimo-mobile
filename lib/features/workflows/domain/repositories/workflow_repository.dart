import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/flow_run.dart';
import '../entities/workflow.dart';

abstract interface class WorkflowRepository {
  Future<Either<Failure, MyWorkflows>> all();
  Future<Either<Failure, Unit>> save(String key, FlowSettings settings);

  /// Stops every workflow, or lets them start again.
  Future<Either<Failure, Unit>> stopAll({required bool stop});
  Future<Either<Failure, RunList>> runs({RunStatus? status, int offset = 0});
  Future<Either<Failure, FlowRun>> run(String id);
}
