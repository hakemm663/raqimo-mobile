import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/proposal.dart';
import '../repositories/proposal_repository.dart';

class GetProposals {
  const GetProposals(this._repo);
  final ProposalRepository _repo;
  Future<Either<Failure, List<Proposal>>> call() => _repo.getAll();
}

class GetProposal {
  const GetProposal(this._repo);
  final ProposalRepository _repo;
  Future<Either<Failure, Proposal>> call(String id) => _repo.getOne(id);
}

class SaveProposal {
  const SaveProposal(this._repo);
  final ProposalRepository _repo;
  Future<Either<Failure, Proposal>> call(ProposalDraft draft, {String? id}) => _repo.save(draft, id: id);
}

class MoveProposal {
  const MoveProposal(this._repo);
  final ProposalRepository _repo;
  Future<Either<Failure, Proposal>> call(String id, ProposalMove move) => _repo.move(id, move);
}

class InvoiceProposal {
  const InvoiceProposal(this._repo);
  final ProposalRepository _repo;
  Future<Either<Failure, String>> call(String id) => _repo.toInvoice(id);
}

class DeleteProposal {
  const DeleteProposal(this._repo);
  final ProposalRepository _repo;
  Future<Either<Failure, Unit>> call(String id) => _repo.delete(id);
}
