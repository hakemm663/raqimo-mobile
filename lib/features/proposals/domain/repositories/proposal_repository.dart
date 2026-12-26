import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/proposal.dart';

enum ProposalMove { send, accept, reject }

abstract interface class ProposalRepository {
  Future<Either<Failure, List<Proposal>>> getAll();
  Future<Either<Failure, Proposal>> getOne(String id);

  /// Creates a draft, or changes [id].
  Future<Either<Failure, Proposal>> save(ProposalDraft draft, {String? id});

  /// Writes down what happened. The server sends nothing to the client.
  Future<Either<Failure, Proposal>> move(String id, ProposalMove move);

  /// Makes an invoice with the same lines; returns its id.
  Future<Either<Failure, String>> toInvoice(String id);
  Future<Either<Failure, Unit>> delete(String id);
}
