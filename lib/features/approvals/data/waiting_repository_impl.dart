import 'package:fpdart/fpdart.dart';

import '../../../core/api/guard_api.dart';
import '../../../core/error/failures.dart';
import '../domain/entities/waiting_card.dart';
import '../domain/repositories/waiting_repository.dart';
import 'waiting_remote_data_source.dart';

class WaitingRepositoryImpl implements WaitingRepository {
  const WaitingRepositoryImpl(this._remote);
  final WaitingRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<WaitingCard>>> getCards() => guardApi(_remote.getCards);

  @override
  Future<Either<Failure, WaitingAnswer>> answer(String cardId, {required bool approve, String? note}) =>
      guardApi(() => _remote.answer(cardId, approve: approve, note: note));
}
