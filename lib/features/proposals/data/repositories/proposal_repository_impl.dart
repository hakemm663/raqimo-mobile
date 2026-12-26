import 'package:fpdart/fpdart.dart';

import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/proposal.dart';
import '../../domain/repositories/proposal_repository.dart';
import '../datasources/proposal_remote_data_source.dart';

class ProposalRepositoryImpl implements ProposalRepository {
  const ProposalRepositoryImpl(this._remote);
  final ProposalRemoteDataSource _remote;

  Future<Either<Failure, T>> _try<T>(Future<T> Function() call) async {
    try {
      return right(await call());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Proposal>>> getAll() => _try(_remote.getAll);
  @override
  Future<Either<Failure, Proposal>> getOne(String id) => _try(() => _remote.getOne(id));
  @override
  Future<Either<Failure, Proposal>> save(ProposalDraft draft, {String? id}) => _try(() => _remote.save(draft, id: id));
  @override
  Future<Either<Failure, Proposal>> move(String id, ProposalMove move) => _try(() => _remote.move(id, move));
  @override
  Future<Either<Failure, String>> toInvoice(String id) => _try(() => _remote.toInvoice(id));
  @override
  Future<Either<Failure, Unit>> delete(String id) => _try(() async {
        await _remote.delete(id);
        return unit;
      });
}
