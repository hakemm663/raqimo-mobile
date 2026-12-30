import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/waiting_card.dart';
import '../../domain/usecases/waiting_usecases.dart';

sealed class WaitingState {
  const WaitingState();
}

class WaitingLoading extends WaitingState {
  const WaitingLoading();
}

class WaitingFailed extends WaitingState {
  const WaitingFailed(this.failure);
  final Failure failure;
}

class WaitingLoaded extends WaitingState {
  const WaitingLoaded(this.cards, {this.answering = const <String>{}});
  final List<WaitingCard> cards;

  /// Cards whose answer is on its way.
  final Set<String> answering;
}

/// What waits for this person. One for the whole app, so the number on Home and
/// in Work is always the number of cards on the page.
class WaitingCubit extends Cubit<WaitingState> {
  WaitingCubit(this._get, this._answer) : super(const WaitingLoading());
  final GetWaitingCards _get;
  final AnswerWaitingCard _answer;

  bool _withLeave = false;
  int _turn = 0;

  int get count => switch (state) {
        WaitingLoaded(:final List<WaitingCard> cards) => cards.length,
        _ => 0,
      };

  /// Another person or business: nothing of the last one stays.
  void reset() {
    _turn++;
    emit(const WaitingLoading());
  }

  Future<void> start({required bool withLeave}) {
    _withLeave = withLeave;
    return load();
  }

  /// Keeps what is on the screen while it asks, and when the line drops.
  Future<void> load() async {
    final int turn = ++_turn;
    if (state is WaitingFailed) emit(const WaitingLoading());
    final Either<Failure, List<WaitingCard>> r = await _get(withLeave: _withLeave);
    if (isClosed || turn != _turn) return;
    final Set<String> answering = _answering;
    r.fold(
      (Failure f) {
        if (state is! WaitingLoaded) emit(WaitingFailed(f));
      },
      (List<WaitingCard> cards) => emit(WaitingLoaded(cards, answering: answering)),
    );
  }

  Set<String> get _answering => switch (state) {
        WaitingLoaded(:final Set<String> answering) => answering,
        _ => const <String>{},
      };

  /// Null when this card is being answered already: two quick taps are one
  /// answer. After it the list is read again, whatever came of it.
  Future<Either<Failure, WaitingAnswer>?> answer(WaitingCard card, {required bool approve, String? note}) async {
    final WaitingState s = state;
    if (s is! WaitingLoaded || s.answering.contains(card.id)) return null;
    emit(WaitingLoaded(s.cards, answering: <String>{...s.answering, card.id}));
    final Either<Failure, WaitingAnswer> r = await _answer(card, approve: approve, note: note);
    if (isClosed) return r;
    if (state case WaitingLoaded(:final List<WaitingCard> cards, :final Set<String> answering)) {
      final Failure? failure = r.getLeft().toNullable();
      final bool over = failure == null ||
          failure is ServerFailure && (failure.code == 'approval_answered' || failure.code == 'approval_expired');
      emit(WaitingLoaded(
        <WaitingCard>[
          for (final WaitingCard c in cards)
            if (!over || c.id != card.id) c,
        ],
        answering: <String>{...answering}..remove(card.id),
      ));
    }
    await load();
    return r;
  }
}
