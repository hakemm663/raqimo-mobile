import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/proposal.dart';
import '../../domain/usecases/proposal_usecases.dart';

typedef ProposalsView = ({List<Proposal> all, bool canWrite});

class ProposalsCubit extends LoadCubit<ProposalsView> {
  ProposalsCubit(this._proposals, super._access);
  final GetProposals _proposals;

  @override
  Future<Either<Failure, ProposalsView>> fetch(WorkspaceAccess? access) async =>
      (await _proposals()).map((List<Proposal> p) => (all: p, canWrite: access?.canWrite('proposals') ?? false));
}

/// A salesperson writes and sends; the invoice is for those who bill.
typedef ProposalView = ({Proposal proposal, bool canWrite, bool canInvoice, bool canDelete});

class ProposalCubit extends LoadCubit<ProposalView> {
  ProposalCubit(this._proposal, super._access, this.id);
  final GetProposal _proposal;
  final String id;

  @override
  Future<Either<Failure, ProposalView>> fetch(WorkspaceAccess? access) async =>
      (await _proposal(id)).map((Proposal p) => (
            proposal: p,
            canWrite: access?.canWrite('proposals') ?? false,
            canInvoice: access?.canWrite('invoices') ?? false,
            canDelete: access?.isManager ?? false,
          ));
}
