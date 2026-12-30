import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../ai_chat/domain/usecases/confirm_proposal.dart';
import '../../../ai_chat/domain/usecases/reject_proposal.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/domain/usecases/workspace_usecases.dart';
import '../entities/waiting_card.dart';
import '../repositories/waiting_repository.dart';

/// Everything that waits for this person, the nearest deadline first. Managers
/// also get the leave requests, which have none and come last.
class GetWaitingCards {
  const GetWaitingCards(this._repo, this._leave);
  final WaitingRepository _repo;
  final GetPendingLeave _leave;

  Future<Either<Failure, List<WaitingCard>>> call({required bool withLeave}) async {
    final Future<Either<Failure, List<LeaveRequest>>>? leave = withLeave ? _leave(const NoParams()) : null;
    final Either<Failure, List<WaitingCard>> cards = await _repo.getCards();
    final Either<Failure, List<LeaveRequest>> asked = await leave ?? right(const <LeaveRequest>[]);
    return cards.flatMap((List<WaitingCard> c) => asked.map((List<LeaveRequest> l) => <WaitingCard>[
          ...<WaitingCard>[...c]..sort(_soonest),
          for (final LeaveRequest r in l) WaitingCard.leave(r, askedAt: r.start),
        ]));
  }

  static int _soonest(WaitingCard a, WaitingCard b) => switch ((a.expiresAt, b.expiresAt)) {
        (final DateTime x, final DateTime y) => x.compareTo(y),
        (null, null) => 0,
        (null, _) => 1,
        (_, null) => -1,
      };
}

/// Sends the answer to whoever asked.
class AnswerWaitingCard {
  const AnswerWaitingCard(this._repo, this._confirm, this._reject, this._leave);
  final WaitingRepository _repo;
  final ConfirmProposal _confirm;
  final RejectProposal _reject;
  final DecideLeave _leave;

  Future<Either<Failure, WaitingAnswer>> call(WaitingCard card, {required bool approve, String? note}) async {
    const WaitingAnswer done = WaitingAnswer();
    return switch (card.source) {
      WaitingSource.workflow =>
        _repo.answer(card.id, approve: approve, note: note == null || note.trim().isEmpty ? null : note.trim()),
      WaitingSource.ai => (await (approve ? _confirm(card.id) : _reject(card.id))).map((_) => done),
      WaitingSource.leave => (await _leave((id: card.id, approve: approve))).map((_) => done),
    };
  }
}
