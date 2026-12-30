import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/waiting_card.dart';

abstract interface class WaitingRepository {
  /// What the workflows and Raqimo AI ask this person. The server decides who
  /// sees what.
  Future<Either<Failure, List<WaitingCard>>> getCards();

  /// The first answer counts; a later one fails with `approval_answered`.
  Future<Either<Failure, WaitingAnswer>> answer(String cardId, {required bool approve, String? note});
}
