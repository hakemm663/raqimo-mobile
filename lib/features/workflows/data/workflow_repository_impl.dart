import 'package:fpdart/fpdart.dart';

import '../../../core/api/guard_api.dart';
import '../../../core/error/failures.dart';
import '../domain/entities/flow_run.dart';
import '../domain/entities/workflow.dart';
import '../domain/repositories/workflow_repository.dart';
import 'workflow_remote_data_source.dart';

class WorkflowRepositoryImpl implements WorkflowRepository {
  const WorkflowRepositoryImpl(this._remote);
  final WorkflowRemoteDataSource _remote;

  @override
  Future<Either<Failure, MyWorkflows>> all() => guardApi(_remote.all);

  @override
  Future<Either<Failure, Unit>> save(String key, FlowSettings settings) =>
      guardApiUnit(() => _remote.save(key, settings));

  @override
  Future<Either<Failure, Unit>> stopAll({required bool stop}) => guardApiUnit(() => _remote.stopAll(stop: stop));

  @override
  Future<Either<Failure, RunList>> runs({RunStatus? status, int offset = 0}) =>
      guardApi(() => _remote.runs(status: status, offset: offset));

  @override
  Future<Either<Failure, FlowRun>> run(String id) => guardApi(() => _remote.run(id));
}
